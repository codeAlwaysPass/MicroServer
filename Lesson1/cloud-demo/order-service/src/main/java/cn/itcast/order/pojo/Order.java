package cn.itcast.order.pojo;

// import cn.itcast.feign.pojo.User; // Feign 学习阶段再启用
import lombok.Data;

@Data
public class Order {
    private Long id;
    private Long price;
    private String name;
    private Integer num;
    private Long userId;
    private User user;
}