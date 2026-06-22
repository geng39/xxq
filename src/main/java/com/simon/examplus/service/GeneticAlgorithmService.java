package com.simon.examplus.service;

import com.simon.examplus.dto.paper.GeneticPaperRequest;
import com.simon.examplus.entity.KnowledgePoint;
import com.simon.examplus.entity.Question;
import com.simon.examplus.entity.QuestionKnowledgePoint;
import com.simon.examplus.mapper.KnowledgePointMapper;
import com.simon.examplus.mapper.QuestionKnowledgePointMapper;
import com.simon.examplus.mapper.QuestionMapper;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

import java.util.*;
import java.util.stream.Collectors;

/**
 * 遗传算法智能组卷引擎
 *
 * 算法参数:
 *   种群规模 = 50, 最大代数 = 100, 交叉概率 = 0.8, 变异概率 = 0.05
 *
 * 适应度函数:
 *   f = w1*难度匹配度 + w2*知识点覆盖率 + w3*题型分布匹配度 + w4*非重复度
 *   默认权重: w1=0.3, w2=0.3, w3=0.2, w4=0.2
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class GeneticAlgorithmService {

    private final QuestionMapper questionMapper;
    private final KnowledgePointMapper knowledgePointMapper;
    private final QuestionKnowledgePointMapper questionKnowledgePointMapper;

    // ===== 算法参数 =====
    private static final int    POP_SIZE        = 50;
    private static final int    MAX_GEN         = 100;
    private static final double CROSSOVER_RATE  = 0.8;
    private static final double MUTATION_RATE   = 0.05;
    private static final double TARGET_FITNESS  = 0.95;

    // ===== 适应度权重 =====
    private static final double W_DIFFICULTY = 0.3;
    private static final double W_KNOWLEDGE  = 0.3;
    private static final double W_TYPE       = 0.2;
    private static final double W_UNIQUE     = 0.2;

    private final Random random = new Random();

    /**
     * 执行遗传算法，返回最优题目列表
     */
    public List<Question> run(GeneticPaperRequest req) {
        // 1. 从数据库加载候选题目（按学科过滤）
        Map<Integer, List<Question>> poolByType = loadCandidates(req);

        // 验证题库是否满足需求
        validatePool(req, poolByType);

        // 2. 初始化种群
        List<int[]> population = initPopulation(req, poolByType);

        // 3. 进化
        double bestFitness = 0;
        int[] bestChromosome = null;
        for (int gen = 0; gen < MAX_GEN; gen++) {
            // 计算适应度
            double[] fitnesses = new double[population.size()];
            for (int i = 0; i < population.size(); i++) {
                fitnesses[i] = calcFitness(population.get(i), req, poolByType);
            }

            // 找最优
            int bestIdx = 0;
            for (int i = 1; i < fitnesses.length; i++) {
                if (fitnesses[i] > fitnesses[bestIdx]) bestIdx = i;
            }
            if (fitnesses[bestIdx] > bestFitness) {
                bestFitness = fitnesses[bestIdx];
                bestChromosome = population.get(bestIdx).clone();
                log.debug("Gen {}: bestFitness = {}", gen, bestFitness);
            }
            if (bestFitness >= TARGET_FITNESS) {
                log.info("遗传算法提前收敛: gen={}, fitness={}", gen, bestFitness);
                break;
            }

            // 产生新一代
            population = nextGeneration(population, fitnesses, bestChromosome, req, poolByType);
        }

        log.info("遗传算法完成: bestFitness={}", bestFitness);
        return decodeChromosome(bestChromosome, poolByType, req);
    }

    // ===== 加载候选题目 =====
    private Map<Integer, List<Question>> loadCandidates(GeneticPaperRequest req) {
        String subject = req.getSubject();

        // 1. 如果指定了知识点，先通过数据库查询匹配的题目ID
        Set<Long> kpQuestionIds = null;
        if (req.getKnowledgePoints() != null && !req.getKnowledgePoints().isEmpty()) {
            List<String> pointNames = req.getKnowledgePoints().stream()
                    .filter(s -> s != null && !s.isBlank())
                    .map(String::trim).toList();

            if (!pointNames.isEmpty()) {
                // 按名称+学科查知识点ID
                List<KnowledgePoint> kps = knowledgePointMapper.selectList(
                        new com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper<KnowledgePoint>()
                                .eq(KnowledgePoint::getSubject, subject)
                                .in(KnowledgePoint::getName, pointNames)
                );
                log.info("[遗传组卷] 知识点名称={}, 匹配到{}个知识点", pointNames, kps.size());

                if (!kps.isEmpty()) {
                    List<Long> kpIds = kps.stream().map(KnowledgePoint::getId).toList();
                    // 查关联表获取题目ID
                    List<QuestionKnowledgePoint> rels = questionKnowledgePointMapper.selectList(
                            new com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper<QuestionKnowledgePoint>()
                                    .in(QuestionKnowledgePoint::getKnowledgePointId, kpIds)
                    );
                    kpQuestionIds = rels.stream().map(QuestionKnowledgePoint::getQuestionId)
                            .collect(Collectors.toSet());
                    log.info("[遗传组卷] 知识点关联题目数={}", kpQuestionIds.size());
                }
            }
        }

        // 2. 按学科加载所有题目（@TableLogic 自动过滤 deleted=0）
        List<Question> all = questionMapper.selectList(
                new com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper<Question>()
                        .eq(Question::getSubject, subject)
        );
        log.info("[遗传组卷] 学科={}, 查询结果: {} 道", subject, all.size());

        // 3. 若指定了知识点，按关联题目ID过滤
        int beforeFilter = all.size();
        if (kpQuestionIds != null) {
            final Set<Long> ids = kpQuestionIds;
            all = all.stream()
                    .filter(q -> ids.contains(q.getId()))
                    .toList();
            log.info("[遗传组卷] 知识点过滤: {}道 → {}道", beforeFilter, all.size());
        }

        // 4. 按题型分组
        final List<Question> finalAll = all;
        Map<Integer, List<Question>> grouped = finalAll.stream()
                .collect(Collectors.groupingBy(Question::getType));
        grouped.forEach((type, list) ->
                log.info("[遗传组卷] 题型{}可用数量: {}", type, list.size()));

        return grouped;
    }

    private void validatePool(GeneticPaperRequest req, Map<Integer, List<Question>> pool) {
        Map<Integer, String> typeNames = Map.of(
                1, "单选题", 2, "多选题", 3, "判断题", 4, "填空题", 5, "简答题");

        // 题型题量检查
        StringBuilder typeLack = new StringBuilder();
        int totalNeeded = 0;
        int totalAvailable = pool.values().stream().mapToInt(List::size).sum();

        for (var entry : req.getTypeRequirements().entrySet()) {
            int type = entry.getKey();
            int needed = entry.getValue();
            totalNeeded += needed;
            int available = pool.getOrDefault(type, List.of()).size();
            if (needed > 0 && available < needed) {
                String typeName = typeNames.getOrDefault(type, "题型" + type);
                typeLack.append(String.format("%s需%d道，当前%d道；", typeName, needed, available));
            }
        }

        // 知识点覆盖检查（基于数据库关联，跳过文本匹配）
        StringBuilder knowledgeLack = new StringBuilder();
        if (req.getKnowledgePoints() != null && !req.getKnowledgePoints().isEmpty()) {
            List<String> pointNames = req.getKnowledgePoints().stream()
                    .filter(s -> s != null && !s.isBlank())
                    .map(String::trim).toList();
            if (!pointNames.isEmpty()) {
                // 查知识点ID
                List<KnowledgePoint> kps = knowledgePointMapper.selectList(
                        new com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper<KnowledgePoint>()
                                .eq(KnowledgePoint::getSubject, req.getSubject())
                                .in(KnowledgePoint::getName, pointNames)
                );
                Set<Long> validKpIds = kps.stream().map(KnowledgePoint::getId).collect(Collectors.toSet());

                for (String pn : pointNames) {
                    boolean found = kps.stream().anyMatch(k -> k.getName().equals(pn));
                    if (!found) {
                        knowledgeLack.append("[").append(pn).append("]未在学科中定义、");
                    } else {
                        // 检查是否有题目关联了该知识点
                        KnowledgePoint kp = kps.stream().filter(k -> k.getName().equals(pn)).findFirst().get();
                        boolean hasQuestion = pool.values().stream().flatMap(List::stream)
                                .anyMatch(q -> validKpIds.contains(kp.getId()));
                        if (!hasQuestion) {
                            knowledgeLack.append("[").append(pn).append("]无题目关联、");
                        }
                    }
                }
            }
        }

        if (!typeLack.isEmpty() || !knowledgeLack.isEmpty()) {
            StringBuilder msg = new StringBuilder("智能组卷失败：");
            if (totalAvailable == 0) {
                msg.append("学科「").append(req.getSubject())
                   .append("」下没有可用题目，请检查题库。");
            } else {
                msg.append("题库").append(totalAvailable).append("道，需求").append(totalNeeded).append("道。");
                if (!typeLack.isEmpty()) {
                    msg.append(" 题型题量不足 [").append(typeLack).append("]");
                }
            }
            if (!knowledgeLack.isEmpty()) {
                String miss = knowledgeLack.substring(0, knowledgeLack.length() - 1);
                msg.append(" 知识点问题 [").append(miss).append("]");
            }
            throw new com.simon.examplus.exception.BusinessException(msg.toString());
        }
    }

    // ===== 染色体编码 =====
    // 染色体: int[] 每个元素是对应题目在该题型 pool 中的索引
    // 结构: [type1_idx0, type1_idx1, ..., type2_idx0, type2_idx1, ...]
    private List<Integer> sortedTypes(GeneticPaperRequest req) {
        List<Integer> types = new ArrayList<>(req.getTypeRequirements().keySet());
        Collections.sort(types);
        return types;
    }

    // ===== 初始化种群 =====
    private List<int[]> initPopulation(GeneticPaperRequest req, Map<Integer, List<Question>> pool) {
        List<int[]> pop = new ArrayList<>();
        List<Integer> types = sortedTypes(req);
        int chromLen = req.getTypeRequirements().values().stream().mapToInt(Integer::intValue).sum();

        for (int p = 0; p < POP_SIZE; p++) {
            int[] chrom = new int[chromLen];
            int offset = 0;
            for (int type : types) {
                int need = req.getTypeRequirements().get(type);
                List<Question> candidates = pool.getOrDefault(type, List.of());
                int[] selected = randomSampleIndices(candidates.size(), need);
                for (int i = 0; i < need; i++) chrom[offset + i] = selected[i];
                offset += need;
            }
            pop.add(chrom);
        }
        return pop;
    }

    // ===== 适应度计算 =====
    private double calcFitness(int[] chrom, GeneticPaperRequest req,
                                Map<Integer, List<Question>> pool) {
        List<Question> questions = decodeChromosome(chrom, pool, req);

        double diffScore    = calcDifficultyScore(questions, req.getTargetDifficulty());
        double knwScore     = calcKnowledgeScore(questions, req);
        double typeScore    = calcTypeScore(questions, req);
        double uniqueScore  = calcUniqueScore(chrom, req, pool);

        return W_DIFFICULTY * diffScore + W_KNOWLEDGE * knwScore
                + W_TYPE * typeScore + W_UNIQUE * uniqueScore;
    }

    private double calcDifficultyScore(List<Question> questions, double target) {
        if (questions.isEmpty()) return 0;
        double avg = questions.stream()
                .mapToInt(Question::getDifficulty).average().orElse(2.0);
        // 差距越小分数越高，差距为0得1.0，差距为2得0
        return Math.max(0, 1.0 - Math.abs(avg - target) / 2.0);
    }

    private double calcTypeScore(List<Question> questions, GeneticPaperRequest req) {
        // 检查各题型数量是否符合要求
        Map<Integer, Long> actual = questions.stream()
                .collect(Collectors.groupingBy(Question::getType, Collectors.counting()));
        double total = 0;
        int count = 0;
        for (var entry : req.getTypeRequirements().entrySet()) {
            long got = actual.getOrDefault(entry.getKey(), 0L);
            total += (double) got / entry.getValue();
            count++;
        }
        return count > 0 ? total / count : 1.0;
    }

    private double calcKnowledgeScore(List<Question> questions, GeneticPaperRequest req) {
        if (req.getKnowledgePoints() == null || req.getKnowledgePoints().isEmpty()) {
            return 1.0;
        }
        List<String> points = req.getKnowledgePoints().stream()
                .filter(s -> s != null && !s.isBlank())
                .map(String::trim)
                .toList();
        if (points.isEmpty()) {
            return 1.0;
        }

        int covered = 0;
        for (String p : points) {
            boolean hit = questions.stream().anyMatch(q -> {
                String title = q.getTitle() == null ? "" : q.getTitle();
                String explanation = q.getExplanation() == null ? "" : q.getExplanation();
                return title.contains(p) || explanation.contains(p);
            });
            if (hit) covered++;
        }
        return (double) covered / points.size();
    }

    private double calcUniqueScore(int[] chrom, GeneticPaperRequest req,
                                    Map<Integer, List<Question>> pool) {
        // 检查染色体内部无重复
        List<Long> ids = decodeChromosome(chrom, pool, req).stream()
                .map(Question::getId).toList();
        Set<Long> unique = new HashSet<>(ids);
        return (double) unique.size() / ids.size();
    }

    // ===== 产生下一代 =====
    private List<int[]> nextGeneration(List<int[]> pop, double[] fitnesses,
                                        int[] elite, GeneticPaperRequest req,
                                        Map<Integer, List<Question>> pool) {
        List<int[]> next = new ArrayList<>();
        // 精英保留
        next.add(elite.clone());

        double totalFit = Arrays.stream(fitnesses).sum();
        while (next.size() < POP_SIZE) {
            int[] p1 = rouletteSelect(pop, fitnesses, totalFit);
            int[] p2 = rouletteSelect(pop, fitnesses, totalFit);
            int[] child = random.nextDouble() < CROSSOVER_RATE
                    ? crossover(p1, p2, req) : p1.clone();
            child = mutate(child, req, pool);
            next.add(child);
        }
        return next;
    }

    private int[] rouletteSelect(List<int[]> pop, double[] fitnesses, double total) {
        double r = random.nextDouble() * total;
        double sum = 0;
        for (int i = 0; i < pop.size(); i++) {
            sum += fitnesses[i];
            if (sum >= r) return pop.get(i);
        }
        return pop.get(pop.size() - 1);
    }

    private int[] crossover(int[] p1, int[] p2, GeneticPaperRequest req) {
        // 分段单点交叉：每种题型段独立交叉，保证数量不变
        List<Integer> types = sortedTypes(req);
        int[] child = new int[p1.length];
        int offset = 0;
        for (int type : types) {
            int need = req.getTypeRequirements().get(type);
            int point = random.nextInt(need + 1);
            // 从 p1 取 [0,point)，从 p2 取 [point,need)
            // 去重处理
            Set<Integer> used = new HashSet<>();
            List<Integer> result = new ArrayList<>();
            for (int i = 0; i < point; i++) { result.add(p1[offset + i]); used.add(p1[offset + i]); }
            for (int i = point; i < need; i++) {
                if (!used.contains(p2[offset + i])) { result.add(p2[offset + i]); used.add(p2[offset + i]); }
                else { result.add(p1[offset + i]); } // fallback
            }
            for (int i = 0; i < need; i++) child[offset + i] = result.get(i);
            offset += need;
        }
        return child;
    }

    private int[] mutate(int[] chrom, GeneticPaperRequest req,
                          Map<Integer, List<Question>> pool) {
        if (random.nextDouble() >= MUTATION_RATE) return chrom;
        List<Integer> types = sortedTypes(req);
        int[] result = chrom.clone();
        int offset = 0;
        for (int type : types) {
            int need = req.getTypeRequirements().get(type);
            List<Question> candidates = pool.getOrDefault(type, List.of());
            if (candidates.size() > need) {
                // 随机替换一个位置
                int pos = random.nextInt(need);
                Set<Integer> current = new HashSet<>();
                for (int i = 0; i < need; i++) current.add(result[offset + i]);
                // 找一个不在当前染色体中的索引
                for (int attempt = 0; attempt < 10; attempt++) {
                    int newIdx = random.nextInt(candidates.size());
                    if (!current.contains(newIdx)) {
                        result[offset + pos] = newIdx;
                        break;
                    }
                }
            }
            offset += need;
        }
        return result;
    }

    // ===== 解码染色体 =====
    private List<Question> decodeChromosome(int[] chrom, Map<Integer, List<Question>> pool,
                                              GeneticPaperRequest req) {
        List<Question> result = new ArrayList<>();
        if (chrom == null) return result;
        List<Integer> types = sortedTypes(req);
        int offset = 0;
        for (int type : types) {
            int need = req.getTypeRequirements().get(type);
            List<Question> candidates = pool.getOrDefault(type, List.of());
            for (int i = 0; i < need; i++) {
                int idx = chrom[offset + i];
                if (idx < candidates.size()) result.add(candidates.get(idx));
            }
            offset += need;
        }
        return result;
    }

    // ===== 工具方法 =====
    private int[] randomSampleIndices(int poolSize, int need) {
        List<Integer> indices = new ArrayList<>();
        for (int i = 0; i < poolSize; i++) indices.add(i);
        Collections.shuffle(indices, random);
        return indices.subList(0, Math.min(need, poolSize))
                .stream().mapToInt(Integer::intValue).toArray();
    }
}
