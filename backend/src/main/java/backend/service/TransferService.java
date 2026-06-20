package backend.service;

import backend.dto.TransactionResponse;
import backend.dto.TransferRequest;
import backend.exception.BadRequestException;
import backend.model.Transaction;
import backend.model.User;
import backend.repository.TransactionRepository;
import backend.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

@Service
@RequiredArgsConstructor
public class TransferService {

    private final UserRepository userRepository;
    private final TransactionRepository transactionRepository;

    public TransactionResponse transfer(User sender, TransferRequest request) {

        User receiver = findRecipient(request.getRecipient())
                .orElseThrow(() -> new BadRequestException("Destinataire introuvable"));

        if (receiver.getId().equals(sender.getId())) {
            throw new BadRequestException("Impossible de transférer de l'argent à soi-même");
        }

        if (sender.getBalance() < request.getAmount()) {
            throw new BadRequestException("Solde insuffisant pour effectuer ce transfert");
        }

        sender.setBalance(sender.getBalance() - request.getAmount());
        receiver.setBalance(receiver.getBalance() + request.getAmount());

        userRepository.save(sender);
        userRepository.save(receiver);

        Transaction transaction = Transaction.builder()
                .senderId(sender.getId())
                .receiverId(receiver.getId())
                .amount(request.getAmount())
                .date(LocalDateTime.now())
                .status("SUCCESS")
                .build();

        transactionRepository.save(transaction);

        return toResponse(transaction);
    }

    public List<TransactionResponse> getHistory(String userId) {
        return transactionRepository.findBySenderIdOrReceiverIdOrderByDateDesc(userId, userId)
                .stream()
                .map(this::toResponse)
                .toList();
    }

    private Optional<User> findRecipient(String recipient) {
        Optional<User> byEmail = userRepository.findByEmail(recipient);
        if (byEmail.isPresent()) {
            return byEmail;
        }
        return userRepository.findByPhone(recipient);
    }

    private TransactionResponse toResponse(Transaction transaction) {
        return TransactionResponse.builder()
                .id(transaction.getId())
                .senderId(transaction.getSenderId())
                .receiverId(transaction.getReceiverId())
                .amount(transaction.getAmount())
                .date(transaction.getDate())
                .status(transaction.getStatus())
                .build();
    }
}