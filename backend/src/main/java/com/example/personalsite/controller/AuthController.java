package com.example.personalsite.controller;

import jakarta.servlet.http.HttpServletRequest;
import org.springframework.security.web.csrf.CsrfToken;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
public class AuthController {
    public record SessionInfo(boolean authenticated, String csrfToken) {}

    @GetMapping("/api/auth/session")
    public SessionInfo session(HttpServletRequest request, CsrfToken csrf) {
        return new SessionInfo(request.isUserInRole("ADMIN"), csrf.getToken());
    }
}
