package sa.edu.imsiu.fawateer.hub.repository;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

import org.springframework.data.jpa.repository.JpaRepository;

import sa.edu.imsiu.fawateer.hub.entity.RegisteredCard;

public interface RegisteredCardRepository extends JpaRepository<RegisteredCard, Integer> {

    Optional<RegisteredCard> findByPar(String par);

    List<RegisteredCard> findByFawateerUserId(UUID fawateerUserId);
}
