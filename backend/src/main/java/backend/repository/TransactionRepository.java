package backend.repository;

import backend.model.Transaction;
import org.springframework.data.mongodb.repository.MongoRepository;

import java.util.List;

public interface TransactionRepository extends MongoRepository<Transaction, String> {

    List<Transaction> findBySenderIdOrReceiverIdOrderByDateDesc(String senderId, String receiverId);
}