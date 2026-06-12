package cn.itcast.order;

import com.netflix.loadbalancer.IRule;
import com.netflix.loadbalancer.RandomRule;
import org.mybatis.spring.annotation.MapperScan;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.cloud.client.loadbalancer.LoadBalanced;
import org.springframework.context.annotation.Bean;
import org.springframework.http.client.SimpleClientHttpRequestFactory;
import org.springframework.web.client.RestTemplate;

import java.net.Proxy;

@MapperScan("cn.itcast.order.mapper")
@SpringBootApplication
// Feign 远程调用（后续学习 Feign 时再启用）
//@EnableFeignClients(clients = UserClient.class,defaultConfiguration = DefaultFeignConfiguration.class)
public class OrderApplication {

    public static void main(String[] args) {
        SpringApplication.run(OrderApplication.class, args);
    }

    /**
     * 创建RestTemplate并注入Spring容器（@LoadBalanced 开启 Ribbon 负载均衡）
     */
    @Bean
    @LoadBalanced
    public RestTemplate restTemplate() {
        // 本地开发若开了 Clash 等代理，需绕过代理，否则调用 userservice 会 502
        SimpleClientHttpRequestFactory factory = new SimpleClientHttpRequestFactory();
        factory.setProxy(Proxy.NO_PROXY);
        return new RestTemplate(factory);
    }

//    @Bean
//    public IRule randomRule() {
//        return new RandomRule();
//    }
}
