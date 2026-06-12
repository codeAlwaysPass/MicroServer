# Eureka
注册包括自己的各种微服务，每个三十秒对服务进行一次心跳检测。

---

# Ribbon
负载均衡组件。

## 原理

![Ribbon 负载均衡](doc/Ribbon负载均衡-.png)

## 负载均衡策略
由IRule接口定义，每一个子接口都是一种规则。
1. ZoneAvoidance 机房位置 
2. RoundRobinRule 轮询
3. RandomRule 随机
4. ...

修改规则
```java
 @Bean
public IRule randomRule() {
    return new RandomRule();
}
```
```yml
userservice:
  ribbon:
    NFLoadBalancerRuleClassName: com.netflix.loadbalancer.RandomRule  # 负载均衡规则
```

### 饥饿加载
Ribbon默认采用懒加载，第一次访问才会创建LoadBalanceClient。第一次访问耗时比较长，200+ms，随后20+ms。

开启饥饿加载
```yml
ribbon:
  eager-load:
    enabled: true # 开启饥饿加载
    clients: # 指定饥饿加载的服务名称
      - userservice
```

--- 

# Nacos注册中心
阿里巴巴产品，现在是SpringCloud中的一个组件。相比Eureka功能丰富一些。

## 服务分级存储模型
### 服务跨集群调用问题
服务调用尽可能选择本地集群的服务，跨集群调用延迟高；本地集群不可能访问，再去访问其他集群

```yml
userservice:
  ribbon:
    NFLoadBalancerRuleClassName: com.alibaba.cloud.nacos.ribbon.NacosRule  # 负载均衡规则
```

配置上述规则后，优先访问本地集群；NacosRule优先选择本地集群，在本地集群多个服务当中，再使用随机的方式实现负载均衡。

### 根据权重负载均衡
使用场景：服务器设备性能有差异

Nacos配置权重越大，访问可能性越高。

当权重为0的时候，就不会访问到该集群；其余情况下，只要本地集群里存在健康、可用、权重大于 0 的实例，并且你启用了 Nacos 的同集群优先逻辑，本地集群仍然会被选中；要让它完全不被选，权重必须是 0，或实例不可用/不健康/不在候选列表。

### 环境隔离 - namespace
Nacos服务存储和数据存储最外层都是一个名为namespace的东西，用来做最外层隔离。

从内到外：
Service/Data -> Group -> Namespace

**在不同namespace下的实例，不能相互访问；不同namespace下的服务相互不可见。**

---

# Nacos VS Eureka
[!Nacos架构图](doc/Nacos架构图.png)

共同点：
1. 都支持服务注册和服务拉取
2. 都支持服务提供者心跳方式做健康监测

不同：
1. Nacos支持服务端主动监测提供者状态；临时实例采用心跳模式，非临时实例主动检查
2. 临时实例心跳不正常会被踢出，非临时不会
3. Nacos支持服务列表变更的消息推送模式。服务列表更新更及时
4. Nacos集群默认采用AP方式，当集群中存在非临时实例时，采用CP模式；Eureka采用AP方式