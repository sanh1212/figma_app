CREATE DATABASE IF NOT EXISTS pawtech_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE pawtech_db;

-- ========================================================
-- Table: users
-- ========================================================
CREATE TABLE IF NOT EXISTS users (
  id VARCHAR(36) PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  email VARCHAR(100) NOT NULL UNIQUE,
  password VARCHAR(255) NOT NULL,
  address VARCHAR(255),
  avatar_path VARCHAR(255),
  points INT DEFAULT 0,
  user_rank INT DEFAULT 1,
  role VARCHAR(20) DEFAULT 'user',
  main_region VARCHAR(100),
  report_count INT DEFAULT 0,
  photo_count INT DEFAULT 0,
  article_count INT DEFAULT 0
);

INSERT INTO users (id, name, email, password, address, avatar_path, points, user_rank, role, main_region, report_count, photo_count, article_count) VALUES
('1', 'Lê Duy Phước', 'phuoc@pawtech.com', '123456', '89 Hồ Biểu Chánh', '', 1000, 1, 'user', 'Việt Nam', 12, 10, 8),
('2', 'Ông Thân Quốc Trường', 'truong@example.com', '123456', 'Hà Nội', '', 700, 2, 'user', 'Việt Nam', 9, 5, 3),
('999', 'Admin Quản Trị', 'admin@pawtech.com', 'admin123', 'Trụ sở Pawtech', '', 9999, 1, 'admin', 'Việt Nam', 0, 0, 0);

-- ========================================================
-- Table: animals
-- ========================================================
CREATE TABLE IF NOT EXISTS animals (
  id VARCHAR(36) PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  scientific_name VARCHAR(100),
  status VARCHAR(50),
  genus VARCHAR(50),
  habitat TEXT,
  characteristics TEXT,
  threats TEXT,
  image_path VARCHAR(255)
);

INSERT INTO animals (id, name, scientific_name, status, genus, habitat, characteristics, threats, image_path) VALUES
('1', 'Sao La', 'Pseudoryx nghetinhensis', 'Nguy cấp nghiêm trọng', 'Bovidae', 'Một trong những loài thú hiếm nhất thế giới, sống ở vùng núi rừng hẻo lánh dãy Trường Sơn tại Việt Nam và Lào.', 'Kích thước cỡ lớn, thân dài tới 1,5m, trọng lượng 80-120kg. Mặt có những vạch trắng hoặc đen nhạt, phần lưng vạch trắng phân cách với chân màu đen nhạt. Bộ lông mềm mượt có xoáy ở giữa mũi và cổ. Sừng thẳng, nhẵn bóng.', 'Loài thú quý hiếm này đang đối mặt với nguy cơ mất môi trường sống và bị săn bắt trộm.', 'img/Chi tiết động vật-Screen_1.png'),
('2', 'Voọc đầu trắng', 'Trachypithecus poliocephalus', 'Nguy cấp nghiêm trọng', 'Cercopithecidae', 'Sống ở rừng nhiệt đới và núi đá vôi tại Việt Nam, đặc biệt là vùng Cát Bà.', 'Linh trưởng với đầu màu trắng đặc trưng, thân màu đen. Sống thành đàn nhỏ.', 'Săn bắt trái phép và mất môi trường sống.', 'img/Thư Viện Động vật-Screen.png'),
('3', 'Hươu Vàng', 'Axis porcinus', 'Nguy cấp', 'Cervidae', 'Đồng bằng và rừng thưa ở Đông Nam Á.', 'Hươu cỡ vừa với bộ lông vàng đặc trưng và đốm trắng.', 'Mất môi trường sống và săn bắt quá mức.', 'img/Trang chủ.png'),
('4', 'Voọc mũi hếch', 'Rhinopithecus avunculus', 'Nguy cấp nghiêm trọng', 'Cercopithecidae', 'Rừng núi phía Bắc Việt Nam.', 'Linh trưởng đặc hữu của Việt Nam với chiếc mũi hếch độc đáo.', 'Chỉ còn khoảng 200 cá thể ngoài tự nhiên.', 'img/Thư Viện Động vật-Screen.png'),
('5', 'Bò tót', 'Bos gaurus', 'Nguy cấp', 'Bovidae', 'Rừng già Tây Nguyên và các vườn quốc gia.', 'Loài bò lớn nhất thế giới hiện còn tồn tại, nặng tới 1000kg.', 'Săn bắt và phá rừng.', 'img/Thư Viện Động vật-Screen-1.png');

-- ========================================================
-- Table: news
-- ========================================================
CREATE TABLE IF NOT EXISTS news (
  id VARCHAR(36) PRIMARY KEY,
  title VARCHAR(255) NOT NULL,
  summary TEXT,
  content TEXT,
  image_path VARCHAR(255),
  category VARCHAR(50),
  published_at DATETIME
);

INSERT INTO news (id, title, summary, content, image_path, category, published_at) VALUES
('1', 'Cháy rừng đe dọa hệ sinh thái tại Anh', 'Các công viên quốc gia tại Vương quốc Anh đang chiến đấu bảo vệ rừng "thiếm khỏe".', 'Các công viên quốc gia tại Vương quốc Anh đang chiến đấu bảo vệ rừng...', 'img/Tin tức 1.png', 'Tin tức', '2025-04-02 00:00:00'),
('2', 'Hậu quả của việc mất cân bằng sinh thái', 'Mất cân bằng sinh thái và tăng nguy cơ dịch bệnh lây từ động vật sang người.', 'Các nghiên cứu cho thấy khi môi trường sống bị phá hủy...', 'img/Tin tức 2.png', 'Tin tức', '2025-03-28 00:00:00'),
('3', 'Tại sao nên làm việc này?', 'Lý do bạn nên tham gia bảo vệ động vật hoang dã.', 'Bảo vệ động vật hoang dã không chỉ là trách nhiệm mà còn là nghĩa vụ...', 'img/Tin tức 3.png', 'Hoạt động', '2025-03-25 00:00:00');

-- ========================================================
-- Table: user_favorites (News)
-- ========================================================
CREATE TABLE IF NOT EXISTS user_favorites (
  user_id VARCHAR(36) NOT NULL,
  news_id VARCHAR(36) NOT NULL,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (user_id, news_id)
);

INSERT INTO user_favorites (user_id, news_id) VALUES
('1', '2');


-- ========================================================
-- Table: reports
-- ========================================================
CREATE TABLE IF NOT EXISTS reports (
  id VARCHAR(36) PRIMARY KEY,
  user_id VARCHAR(36),
  code VARCHAR(20) NOT NULL,
  title VARCHAR(255) NOT NULL,
  description TEXT,
  location VARCHAR(255),
  report_type VARCHAR(100),
  severity VARCHAR(50),
  status VARCHAR(50) DEFAULT 'Mới',
  evidence_count INT DEFAULT 0,
  reported_at DATETIME,
  image_path VARCHAR(255),
  assigned_to VARCHAR(36) NULL
);

INSERT INTO reports (id, code, title, description, location, report_type, severity, status, evidence_count, reported_at) VALUES
('1', 'RPT-001', 'Phát hiện bẫy thú tại Yên Tử', 'Người báo cáo phát hiện nhiều bẫy kẹp kim loại được đặt dọc theo lối mòn...', 'Quảng Ninh', 'Săn bắt trái phép', 'Cao', 'Mới', 3, '2025-04-02 08:32:00'),
('2', 'RPT-002', 'Buôn bán sừng tê giác online', 'Phát hiện tài khoản mạng xã hội rao bán sừng tê giác với giá cao.', 'Hà Nội', 'Buôn bán động vật', 'Nghiêm trọng', 'Đang xử lý', 5, '2025-04-01 22:10:00'),
('3', 'RPT-003', 'Chặt phá rừng ở Tây Nguyên', 'Phát hiện hàng chục công nhân chặt phá rừng già tại khu vực bảo tồn.', 'Đắk Lắk', 'Phá hủy môi trường', 'Cao', 'Đang xử lý', 8, '2025-04-01 14:45:00');

-- ========================================================
-- Table: volunteer_events
-- ========================================================
CREATE TABLE IF NOT EXISTS volunteer_events (
  id VARCHAR(36) PRIMARY KEY,
  title VARCHAR(255) NOT NULL,
  location VARCHAR(255),
  start_date DATETIME,
  end_date DATETIME,
  image_path VARCHAR(255)
);

INSERT INTO volunteer_events (id, title, location, start_date, end_date, image_path) VALUES
('1', 'Chương trình bảo tồn tại Vườn quốc gia Côn Đảo', 'Côn Đảo', '2025-08-25 00:00:00', '2025-08-30 00:00:00', 'img/Trang chủ.png'),
('2', 'Hoạt động tình nguyện tại Bù Gia Mập', 'Bình Phước', '2025-08-25 00:00:00', '2025-08-30 00:00:00', 'img/Trang chủ.png');
