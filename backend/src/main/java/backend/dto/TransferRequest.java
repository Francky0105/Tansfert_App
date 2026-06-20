package backend.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Positive;
import lombok.Data;

@Data
public class TransferRequest {

    @NotBlank(message = "Le destinataire est obligatoire (email ou téléphone)")
    private String recipient; // email ou numéro de téléphone

    @Positive(message = "Le montant doit être strictement positif")
    private long amount;
}