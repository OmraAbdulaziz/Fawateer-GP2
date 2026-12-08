package sa.edu.imsiu.fawateer.pos.repository;

import java.util.List;

import org.springframework.data.jpa.repository.JpaRepository;

import sa.edu.imsiu.fawateer.pos.entity.Invoice;

public interface InvoiceRepository extends JpaRepository<Invoice, Long> {

    List<Invoice> findTop10ByOrderByIdDesc();

    /** Used to build the shop's next invoice number. */
    long countByShopId(Integer shopId);
}
