package com.example.personalsite.controller;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.example.personalsite.common.Result;
import com.example.personalsite.entity.Article;
import com.example.personalsite.entity.Profile;
import com.example.personalsite.entity.Project;
import com.example.personalsite.mapper.ArticleMapper;
import com.example.personalsite.mapper.ProfileMapper;
import com.example.personalsite.mapper.ProjectMapper;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.time.LocalDateTime;
import java.time.YearMonth;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

/**
 * 后台管理接口：个人信息、作品、文章的增删改查与数据统计。
 * 统一挂在 /api/admin 下，与前台只读接口（/api/profile、/api/projects、/api/articles）互不影响。
 */
@RestController
@RequestMapping("/api/admin")
public class AdminController {

    private final ProfileMapper profileMapper;
    private final ProjectMapper projectMapper;
    private final ArticleMapper articleMapper;

    public AdminController(ProfileMapper profileMapper, ProjectMapper projectMapper, ArticleMapper articleMapper) {
        this.profileMapper = profileMapper;
        this.projectMapper = projectMapper;
        this.articleMapper = articleMapper;
    }

    /* ==================== 数据统计 ==================== */

    // GET /api/admin/stats：汇总各表数量、标签/技术栈分布、近 6 个月发文量
    @GetMapping("/stats")
    public Result<Map<String, Object>> stats() {
        List<Project> projects = projectMapper.selectList(
                new LambdaQueryWrapper<Project>().orderByAsc(Project::getSortOrder).orderByAsc(Project::getId));
        List<Article> articles = articleMapper.selectList(
                new LambdaQueryWrapper<Article>().orderByDesc(Article::getCreatedAt));
        Profile profile = profileMapper.selectById(1L);

        Map<String, Object> data = new LinkedHashMap<>();
        data.put("projectCount", projects.size());
        data.put("articleCount", articles.size());

        long tagCount = articles.stream()
                .map(Article::getTag)
                .filter(t -> t != null && !t.isBlank())
                .map(String::trim)
                .distinct()
                .count();
        data.put("tagCount", tagCount);

        data.put("skillCount", splitList(profile == null ? null : profile.getSkills()).size());

        int totalWords = articles.stream()
                .mapToInt(a -> a.getContent() == null ? 0 : a.getContent().length())
                .sum();
        data.put("totalWords", totalWords);
        data.put("avgWords", articles.isEmpty() ? 0 : Math.round((float) totalWords / articles.size()));

        // 标签分布（按数量降序）
        Map<String, Long> tagMap = articles.stream()
                .map(Article::getTag)
                .filter(t -> t != null && !t.isBlank())
                .map(String::trim)
                .collect(Collectors.groupingBy(t -> t, Collectors.counting()));
        data.put("tagDistribution", toNameCountList(tagMap));

        // 技术栈分布（按被项目使用的次数降序）
        Map<String, Long> techMap = new HashMap<>();
        for (Project p : projects) {
            for (String tech : splitList(p.getTechStack())) {
                techMap.merge(tech, 1L, Long::sum);
            }
        }
        data.put("techDistribution", toNameCountList(techMap));

        // 近 6 个月发文量（含本月，从早到晚）
        YearMonth now = YearMonth.now();
        List<Map<String, Object>> monthly = new ArrayList<>();
        for (int i = 5; i >= 0; i--) {
            YearMonth ym = now.minusMonths(i);
            long count = articles.stream()
                    .filter(a -> a.getCreatedAt() != null && YearMonth.from(a.getCreatedAt()).equals(ym))
                    .count();
            Map<String, Object> item = new LinkedHashMap<>();
            item.put("month", ym.toString());
            item.put("count", count);
            monthly.add(item);
        }
        data.put("monthly", monthly);

        // 最近 5 篇文章
        List<Map<String, Object>> recent = new ArrayList<>();
        for (Article a : articles.stream().limit(5).toList()) {
            Map<String, Object> item = new LinkedHashMap<>();
            item.put("id", a.getId());
            item.put("title", a.getTitle());
            item.put("tag", a.getTag());
            item.put("createdAt", a.getCreatedAt());
            recent.add(item);
        }
        data.put("recentArticles", recent);

        return Result.ok(data);
    }

    /* ==================== 个人信息（单条记录，查 + 改） ==================== */

    @GetMapping("/profile")
    public Result<Profile> getProfile() {
        return Result.ok(profileMapper.selectById(1L));
    }

    @PutMapping("/profile")
    public Result<Profile> updateProfile(@RequestBody Profile profile) {
        if (profile.getName() == null || profile.getName().isBlank()) {
            return Result.error(400, "姓名不能为空");
        }
        profile.setId(1L);
        // 记录不存在时自动创建，避免首次部署保存失败
        if (profileMapper.selectById(1L) == null) {
            profileMapper.insert(profile);
        } else {
            profileMapper.updateById(profile);
        }
        return Result.ok(profileMapper.selectById(1L));
    }

    /* ==================== 作品管理 ==================== */

    @GetMapping("/projects")
    public Result<List<Project>> listProjects() {
        return Result.ok(projectMapper.selectList(
                new LambdaQueryWrapper<Project>().orderByAsc(Project::getSortOrder).orderByAsc(Project::getId)));
    }

    @PostMapping("/projects")
    public Result<Project> createProject(@RequestBody Project project) {
        if (project.getName() == null || project.getName().isBlank()) {
            return Result.error(400, "作品名称不能为空");
        }
        project.setId(null);
        if (project.getSortOrder() == null) {
            project.setSortOrder(0);
        }
        projectMapper.insert(project);
        return Result.ok(project);
    }

    @PutMapping("/projects/{id}")
    public Result<Project> updateProject(@PathVariable Long id, @RequestBody Project project) {
        if (projectMapper.selectById(id) == null) {
            return Result.error(404, "作品不存在");
        }
        if (project.getName() == null || project.getName().isBlank()) {
            return Result.error(400, "作品名称不能为空");
        }
        project.setId(id);
        projectMapper.updateById(project);
        return Result.ok(projectMapper.selectById(id));
    }

    @DeleteMapping("/projects/{id}")
    public Result<Void> deleteProject(@PathVariable Long id) {
        if (projectMapper.deleteById(id) == 0) {
            return Result.error(404, "作品不存在");
        }
        return Result.<Void>ok(null);
    }

    /* ==================== 文章管理 ==================== */

    // 支持按标题 / 摘要 / 标签模糊搜索
    @GetMapping("/articles")
    public Result<List<Article>> listArticles(@RequestParam(required = false) String keyword) {
        LambdaQueryWrapper<Article> wrapper = new LambdaQueryWrapper<>();
        if (keyword != null && !keyword.isBlank()) {
            String kw = keyword.trim();
            wrapper.and(w -> w.like(Article::getTitle, kw)
                    .or().like(Article::getSummary, kw)
                    .or().like(Article::getTag, kw));
        }
        wrapper.orderByDesc(Article::getCreatedAt);
        return Result.ok(articleMapper.selectList(wrapper));
    }

    @GetMapping("/articles/{id}")
    public Result<Article> getArticle(@PathVariable Long id) {
        Article article = articleMapper.selectById(id);
        if (article == null) {
            return Result.error(404, "文章不存在");
        }
        return Result.ok(article);
    }

    @PostMapping("/articles")
    public Result<Article> createArticle(@RequestBody Article article) {
        if (article.getTitle() == null || article.getTitle().isBlank()) {
            return Result.error(400, "文章标题不能为空");
        }
        article.setId(null);
        if (article.getCreatedAt() == null) {
            article.setCreatedAt(LocalDateTime.now());
        }
        articleMapper.insert(article);
        return Result.ok(article);
    }

    @PutMapping("/articles/{id}")
    public Result<Article> updateArticle(@PathVariable Long id, @RequestBody Article article) {
        Article old = articleMapper.selectById(id);
        if (old == null) {
            return Result.error(404, "文章不存在");
        }
        if (article.getTitle() == null || article.getTitle().isBlank()) {
            return Result.error(400, "文章标题不能为空");
        }
        article.setId(id);
        // 未选择发布时间时保留原值
        if (article.getCreatedAt() == null) {
            article.setCreatedAt(old.getCreatedAt());
        }
        articleMapper.updateById(article);
        return Result.ok(articleMapper.selectById(id));
    }

    @DeleteMapping("/articles/{id}")
    public Result<Void> deleteArticle(@PathVariable Long id) {
        if (articleMapper.deleteById(id) == 0) {
            return Result.error(404, "文章不存在");
        }
        return Result.<Void>ok(null);
    }

    /* ==================== 工具方法 ==================== */

    // 逗号分隔字符串 → 去空去重列表
    private List<String> splitList(String raw) {
        if (raw == null || raw.isBlank()) {
            return List.of();
        }
        return Arrays.stream(raw.split(","))
                .map(String::trim)
                .filter(s -> !s.isEmpty())
                .distinct()
                .toList();
    }

    // 计数 Map → [{ name, count }]，按数量降序
    private List<Map<String, Object>> toNameCountList(Map<String, Long> map) {
        return map.entrySet().stream()
                .sorted((a, b) -> Long.compare(b.getValue(), a.getValue()))
                .map(e -> {
                    Map<String, Object> item = new LinkedHashMap<>();
                    item.put("name", e.getKey());
                    item.put("count", e.getValue());
                    return item;
                })
                .toList();
    }
}
