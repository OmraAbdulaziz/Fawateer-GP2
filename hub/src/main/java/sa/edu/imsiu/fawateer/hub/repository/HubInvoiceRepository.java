package sa.edu.imsiu.fawateer.hub.repository;

import java.util.List;

import org.springframework.data.jpa.repository.JpaRepository;

import sa.edu.imsiu.fawateer.hub.entity.HubInvoice;

public interface HubInvoiceRepository extends JpaRepository<HubInvoice, Long> {

    /** Used so that a POS invoice is never forwarded twice. */
    boolean existsByPosInvoiceId(Long posInvoiceId);

    List<HubInvoice> findTop20ByOrderByIdDesc();
}
