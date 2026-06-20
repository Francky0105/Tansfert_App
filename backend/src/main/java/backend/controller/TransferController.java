package backend.controller;

import backend.dto.TransactionResponse;
import backend.dto.TransferRequest;
import backend.model.User;
import backend.security.CurrentUserProvider;
import backend.service.TransferService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/transfers")
@RequiredArgsConstructor
public class TransferController {

    private final TransferService transferService;
    private final CurrentUserProvider currentUserProvider;

    @PostMapping
    public ResponseEntity<TransactionResponse> transfer(@Valid @RequestBody TransferRequest request,
                                                          Authentication authentication) {
        User sender = currentUserProvider.getCurrentUser(authentication);
        TransactionResponse response = transferService.transfer(sender, request);
        return ResponseEntity.status(HttpStatus.CREATED).body(response);
    }

    @GetMapping("/history")
    public ResponseEntity<List<TransactionResponse>> history(Authentication authentication) {
        User user = currentUserProvider.getCurrentUser(authentication);
        List<TransactionResponse> history = transferService.getHistory(user.getId());
        return ResponseEntity.ok(history);
    }
}