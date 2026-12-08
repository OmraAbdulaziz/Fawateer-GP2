package sa.edu.imsiu.fawateer.pos.repository;

import java.util.List;

import org.springframework.data.jpa.repository.JpaRepository;

import sa.edu.imsiu.fawateer.pos.entity.Product;

public interface ProductRepository extends JpaRepository<Product, Integer> {

    List<Product> findByShopIdOrderById(Integer shopId);
}
