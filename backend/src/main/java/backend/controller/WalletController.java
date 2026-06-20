package backend.controller;

import backend.dto.BalanceResponse;
import backend.model.User;
import backend.security.CurrentUserProvider;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/wallet")
@RequiredArgsConstructor
public class WalletController {

    private final CurrentUserProvider currentUserProvider;

    @GetMapping("/balance")
    public BalanceResponse getBalance(Authentication authentication) {
        User user = currentUserProvider.getCurrentUser(authentication);
        return new BalanceResponse(user.getBalance());
    }
}