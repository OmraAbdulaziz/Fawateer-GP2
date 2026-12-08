package sa.edu.imsiu.fawateer.hub.repository;

import java.util.Optional;

import org.springframework.data.jpa.repository.JpaRepository;

import sa.edu.imsiu.fawateer.hub.entity.PartnerShop;

public interface PartnerShopRepository extends JpaRepository<PartnerShop, Integer> {

    Optional<PartnerShop> findByVatNumber(String vatNumber);
}
