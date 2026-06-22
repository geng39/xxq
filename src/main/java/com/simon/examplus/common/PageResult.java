package com.simon.examplus.common;

import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import lombok.Data;

import java.util.List;

/**
 * 分页响应结果
 */
@Data
public class PageResult<T> {

    private Long total;
    private Long current;
    private Long size;
    private Long pages;
    private List<T> records;

    public static <T> PageResult<T> of(Page<T> page) {
        PageResult<T> result = new PageResult<>();
        result.total = page.getTotal();
        result.current = page.getCurrent();
        result.size = page.getSize();
        result.pages = page.getPages();
        result.records = page.getRecords();
        return result;
    }

    public static <T> PageResult<T> of(List<T> records, long total, long current, long size) {
        PageResult<T> result = new PageResult<>();
        result.total = total;
        result.current = current;
        result.size = size;
        result.pages = (long) Math.ceil((double) total / size);
        result.records = records;
        return result;
    }
}
