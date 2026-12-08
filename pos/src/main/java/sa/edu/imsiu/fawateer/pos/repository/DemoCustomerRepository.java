package sa.edu.imsiu.fawateer.pos.repository;

import org.springframework.data.jpa.repository.JpaRepository;

import sa.edu.imsiu.fawateer.pos.entity.DemoCustomer;

public interface DemoCustomerRepository extends JpaRepository<DemoCustomer, Integer> {
}
