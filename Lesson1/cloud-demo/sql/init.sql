-- cloud-demo 初始化脚本（黑马微服务教程标准数据）

CREATE DATABASE IF NOT EXISTS cloud_user DEFAULT CHARACTER SET utf8mb4;
USE cloud_user;

DROP TABLE IF EXISTS tb_user;
CREATE TABLE tb_user (
    id       BIGINT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(50),
    address  VARCHAR(255)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT INTO tb_user (id, username, address) VALUES
(1, '柳岩', '湖南省衡阳市'),
(2, '文二狗', '陕西省西安市'),
(3, '华安', '河北省沧州市'),
(4, '张无忌', '湖北省十堰市'),
(5, '张晓霞', '辽宁省沈阳市'),
(6, '二姐', '江苏省南京市');

CREATE DATABASE IF NOT EXISTS cloud_order DEFAULT CHARACTER SET utf8mb4;
USE cloud_order;

DROP TABLE IF EXISTS tb_order;
CREATE TABLE tb_order (
    id      BIGINT PRIMARY KEY AUTO_INCREMENT,
    price   BIGINT,
    name    VARCHAR(100),
    num     INT,
    user_id BIGINT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT INTO tb_order (id, price, name, num, user_id) VALUES
(101, 80, '雅客', 1, 2),
(102, 30, '绿茶', 2, 1),
(103, 20, '冰红茶', 3, 2);
