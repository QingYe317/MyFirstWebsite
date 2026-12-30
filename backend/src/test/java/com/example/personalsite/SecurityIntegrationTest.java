package com.example.personalsite;

import com.fasterxml.jackson.databind.ObjectMapper;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.mock.web.MockHttpSession;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.springframework.test.context.jdbc.Sql;
import org.springframework.test.web.servlet.MockMvc;

import java.util.UUID;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@SpringBootTest(properties = {
        "spring.datasource.url=jdbc:h2:mem:tests;MODE=MySQL;DB_CLOSE_DELAY=-1",
        "spring.datasource.username=sa", "spring.datasource.password="
})
@AutoConfigureMockMvc
@Sql("/schema.sql")
class SecurityIntegrationTest {
    private static final String PASSWORD = UUID.randomUUID().toString();

    @DynamicPropertySource
    static void admin(DynamicPropertyRegistry registry) {
        String hash = new BCryptPasswordEncoder().encode(PASSWORD);
        registry.add("ADMIN_PASSWORD_HASH", () -> hash);
    }

    @Autowired MockMvc mvc;
    @Autowired ObjectMapper json;

    private String token(MockHttpSession session, boolean authenticated) throws Exception {
        String body = mvc.perform(get("/api/auth/session").session(session))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.authenticated").value(authenticated))
                .andReturn().getResponse().getContentAsString();
        return json.readTree(body).get("csrfToken").asText();
    }

    @Test
    void publicReadsAndMissingArticle() throws Exception {
        for (String path : new String[]{"/api/articles", "/api/projects", "/api/profile"}) {
            mvc.perform(get(path)).andExpect(status().isOk()).andExpect(jsonPath("$.code").value(200));
        }
        mvc.perform(get("/api/articles/999")).andExpect(status().isNotFound())
                .andExpect(jsonPath("$.code").value(404));
    }

    @Test
    void anonymousCannotReadOrWriteAdminEvenWithCsrfToken() throws Exception {
        MockHttpSession session = new MockHttpSession();
        mvc.perform(get("/api/admin/stats")).andExpect(status().isUnauthorized());
        mvc.perform(delete("/api/admin/articles/1").session(session)
                .header("X-CSRF-TOKEN", token(session, false))).andExpect(status().isUnauthorized());
        mvc.perform(post("/api/auth/login").session(session)
                .header("X-CSRF-TOKEN", token(session, false))
                .param("username", "admin").param("password", "wrong")).andExpect(status().isUnauthorized());
    }

    @Test
    void loginProtectedWriteAndLogout() throws Exception {
        MockHttpSession session = new MockHttpSession();
        mvc.perform(post("/api/auth/login").session(session)
                .param("username", "admin").param("password", PASSWORD)).andExpect(status().isForbidden());
        mvc.perform(post("/api/auth/login").session(session)
                .header("X-CSRF-TOKEN", token(session, false))
                .param("username", "admin").param("password", PASSWORD)).andExpect(status().isNoContent());
        String csrf = token(session, true);
        mvc.perform(get("/api/admin/stats").session(session)).andExpect(status().isOk());
        mvc.perform(post("/api/admin/articles").session(session)).andExpect(status().isForbidden());
        mvc.perform(post("/api/admin/articles").session(session).header("X-CSRF-TOKEN", csrf)
                .contentType(MediaType.APPLICATION_JSON).content("{\"title\":\"test\"}"))
                .andExpect(status().isOk()).andExpect(jsonPath("$.data.title").value("test"));
        mvc.perform(post("/api/auth/logout").session(session).header("X-CSRF-TOKEN", csrf))
                .andExpect(status().isNoContent());
        org.junit.jupiter.api.Assertions.assertTrue(session.isInvalid());
    }
}
