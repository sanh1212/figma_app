import 'package:mysql_client/mysql_client.dart';
import 'dart:convert';
import 'dart:io';
import '../models/models.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  MySQLConnection? _conn;
  String? lastError;

  Future<void> connect() async {
    try {
      if (_conn != null && _conn!.connected) return;
      lastError = null;
      print('--- Connecting to Database... ---');
      _conn = await MySQLConnection.createConnection(
        host: Platform.isAndroid ? '10.0.2.2' : 'localhost',
        port: 3306,
        userName: 'pawtech_user',
        password: 'Pawtech@123',
        databaseName: 'pawtech_db',
      ).timeout(const Duration(seconds: 5));
      
      await _conn!.connect().timeout(const Duration(seconds: 5));
      print('Connected to MySQL Database at ${Platform.isAndroid ? '10.0.2.2' : 'localhost'}');
      
      // AUTO-MIGRATION: Ensure schema is up to date
      await _migrateSchema();
    } catch (e) {
      lastError = e.toString();
      print('!!! Database connection error: ${e.toString()}');
      print('Tip: Make sure the computer running MySQL is at ${Platform.isAndroid ? '10.0.2.2' : 'localhost'} and firewall allows 3306.');
      _conn = null;
    }
  }

  Future<void> _migrateSchema() async {
    if (_conn == null || !_conn!.connected) return;
    try {
      print('--- Checking Database Schema Migration... ---');
      
      // 1. Add extra_images column to animals table if missing
      // We check description to see if column exists
      final checkTable = await _conn!.execute("DESCRIBE animals");
      bool hasExtraImages = false;
      for (final row in checkTable.rows) {
        if (row.colAt(0) == 'extra_images') {
          hasExtraImages = true;
          break;
        }
      }
      
      if (!hasExtraImages) {
        print('>>> Migrating: Adding missing column [extra_images] to [animals] table...');
        await _conn!.execute("ALTER TABLE animals ADD COLUMN extra_images TEXT AFTER image_path");
        print('>>> Migration SUCCESS: Column [extra_images] added.');
      } else {
        print('>>> Schema is already up to date.');
      }
    } catch (e) {
      print('!!! Migration error: ${e.toString()}');
    }
  }

  Future<AppUser?> login(String email, String password) async {
    try {
      if (_conn == null || !_conn!.connected) await connect();
      if (_conn == null || !_conn!.connected) return null;

      final result = await _conn!.execute(
        "SELECT * FROM users WHERE email = :email AND password = :password",
        {"email": email, "password": password},
      );

      if (result.rows.isEmpty) return null;

      final row = result.rows.first;
      return AppUser(
        id: row.colByName('id') ?? '',
        name: row.colByName('name') ?? '',
        email: row.colByName('email') ?? '',
        address: row.colByName('address') ?? '',
        avatarPath: row.colByName('avatar_path') ?? '',
        points: int.tryParse(row.colByName('points') ?? '0') ?? 0,
        rank: int.tryParse(row.colByName('user_rank') ?? '1') ?? 1,
        role: row.colByName('role') ?? 'user',
        mainRegion: row.colByName('main_region') ?? '',
        reportCount: int.tryParse(row.colByName('report_count') ?? '0') ?? 0,
        photoCount: int.tryParse(row.colByName('photo_count') ?? '0') ?? 0,
        articleCount: int.tryParse(row.colByName('article_count') ?? '0') ?? 0,
      );
    } catch (e) {
      print('Login error: ${e.toString()}');
      return null;
    }
  }

  Future<List<Animal>> getAnimals() async {
    if (_conn == null) await connect();
    if (_conn == null) return [];
    try {
      final res = await _conn!.execute("SELECT * FROM animals");
      return res.rows.map((row) {
        final List<String> extra = row.colByName('extra_images') != null && row.colByName('extra_images')!.isNotEmpty
            ? List<String>.from(jsonDecode(row.colByName('extra_images')!))
            : [];
            
        return Animal(
          id: row.colByName('id') ?? '',
          name: row.colByName('name') ?? '',
          scientificName: row.colByName('scientific_name') ?? '',
          status: row.colByName('status') ?? '',
          genus: row.colByName('genus') ?? '',
          habitat: row.colByName('habitat') ?? '',
          characteristics: row.colByName('characteristics') ?? '',
          threats: row.colByName('threats') ?? '',
          imagePath: row.colByName('image_path') ?? '',
          extraImages: extra,
        );
      }).toList();
    } catch (_) {
      return [];
    }
  }

  Future<List<NewsItem>> getNews() async {
    try {
      if (_conn == null || !_conn!.connected) await connect();
      if (_conn == null || !_conn!.connected) return [];
      
      final res = await _conn!.execute("SELECT * FROM news");
      return res.rows.map((row) {
        String imgPath = row.colByName('image_path') ?? '';
        
        // AUTO-CORRECT: Map broken SQL paths to existing asset files
        if (imgPath.contains('Tin tức 1')) imgPath = 'img/chayrung.jpg';
        if (imgPath.contains('Tin tức 2')) imgPath = 'img/baodom.png';
        if (imgPath.contains('Tin tức 3')) imgPath = 'img/tintuc.png';
        if (imgPath.isEmpty) imgPath = 'img/tintuc.png'; // Fallback
            
        return NewsItem(
          id: row.colByName('id') ?? '',
          title: row.colByName('title') ?? '',
          summary: row.colByName('summary') ?? '',
          content: row.colByName('content') ?? '',
          imagePath: imgPath,
          category: row.colByName('category') ?? '',
          publishedAt: DateTime.tryParse(row.colByName('published_at') ?? '') ?? DateTime.now(),
        );
      }).toList();
    } catch (_) {
      return [];
    }
  }

  Future<List<ViolationReport>> getReports() async {
    if (_conn == null) await connect();
    if (_conn == null) return [];
    try {
      final res = await _conn!.execute("SELECT * FROM reports");
      return res.rows.map((row) {
        return ViolationReport(
          id: row.colByName('id') ?? '',
          userId: row.colByName('user_id'),
          code: row.colByName('code') ?? '',
          title: row.colByName('title') ?? '',
          description: row.colByName('description') ?? '',
          location: row.colByName('location') ?? '',
          type: row.colByName('report_type') ?? '',
          severity: row.colByName('severity') ?? '',
          status: row.colByName('status') ?? '',
          evidenceCount: int.tryParse(row.colByName('evidence_count') ?? '0') ?? 0,
          reportedAt: DateTime.tryParse(row.colByName('reported_at') ?? '') ?? DateTime.now(),
          imagePath: row.colByName('image_path'),
          assignedTo: row.colByName('assigned_to'),
        );
      }).toList();
    } catch (_) {
      return [];
    }
  }

  Future<bool> insertNews(NewsItem news) async {
    try {
      if (_conn == null || !_conn!.connected) await connect();
      if (_conn == null || !_conn!.connected) return false;

      await _conn!.execute(
        "INSERT INTO news (id, title, summary, content, image_path, category, published_at) "
        "VALUES (:id, :title, :summary, :content, :img, :category, :publishedAt)",
        {
          "id": news.id,
          "title": news.title,
          "summary": news.summary,
          "content": news.content,
          "img": news.imagePath,
          "category": news.category,
          "publishedAt": news.publishedAt.toIso8601String().replaceAll('T', ' ').substring(0, 19),
        },
      );
      return true;
    } catch (e) {
      print('Insert news error: ${e.toString()}');
      return false;
    }
  }

  Future<List<AppUser>> getUsers() async {
    if (_conn == null) await connect();
    if (_conn == null) return [];
    try {
      final res = await _conn!.execute("SELECT * FROM users");
      return res.rows.map((row) {
        return AppUser(
          id: row.colByName('id') ?? '',
          name: row.colByName('name') ?? '',
          email: row.colByName('email') ?? '',
          address: row.colByName('address') ?? '',
          avatarPath: row.colByName('avatar_path') ?? '',
          points: int.tryParse(row.colByName('points') ?? '0') ?? 0,
          rank: int.tryParse(row.colByName('user_rank') ?? '1') ?? 1,
          role: row.colByName('role') ?? 'user',
          mainRegion: row.colByName('main_region') ?? '',
          reportCount: int.tryParse(row.colByName('report_count') ?? '0') ?? 0,
          photoCount: int.tryParse(row.colByName('photo_count') ?? '0') ?? 0,
          articleCount: int.tryParse(row.colByName('article_count') ?? '0') ?? 0,
        );
      }).toList();
    } catch (_) {
      return [];
    }
  }

  Future<List<VolunteerEvent>> getEvents() async {
    if (_conn == null) await connect();
    if (_conn == null) return [];
    try {
      final res = await _conn!.execute("SELECT * FROM volunteer_events");
      return res.rows.map((row) {
        return VolunteerEvent(
          id: row.colByName('id') ?? '',
          title: row.colByName('title') ?? '',
          location: row.colByName('location') ?? '',
          startDate: DateTime.tryParse(row.colByName('start_date') ?? '') ?? DateTime.now(),
          endDate: DateTime.tryParse(row.colByName('end_date') ?? '') ?? DateTime.now(),
          imagePath: row.colByName('image_path') ?? '',
        );
      }).toList();
    } catch (_) {
      return [];
    }
  }
  Future<bool> insertAnimal(Animal animal) async {
    if (_conn == null) await connect();
    if (_conn == null) return false;
    try {
      await _conn!.execute(
        "INSERT INTO animals (id, name, scientific_name, status, genus, habitat, characteristics, threats, image_path, extra_images) "
        "VALUES (:id, :name, :sci, :status, :genus, :habitat, :char, :threats, :img, :extra)",
        {
          "id": animal.id,
          "name": animal.name,
          "sci": animal.scientificName,
          "status": animal.status,
          "genus": animal.genus,
          "habitat": animal.habitat,
          "char": animal.characteristics,
          "threats": animal.threats,
          "img": animal.imagePath,
          "extra": jsonEncode(animal.extraImages),
        },
      );
      return true;
    } catch (e) {
      print('Insert animal error: ${e.toString()}');
      return false;
    }
  }

  Future<bool> updateAnimal(Animal animal) async {
    try {
      if (_conn == null || !_conn!.connected) {
        await connect();
      }
      if (_conn == null || !_conn!.connected) return false;

      await _conn!.execute(
        "UPDATE animals SET name = :name, scientific_name = :sci, status = :status, genus = :genus, "
        "habitat = :habitat, characteristics = :char, threats = :threats, image_path = :img, extra_images = :extra WHERE id = :id",
        {
          "id": animal.id,
          "name": animal.name,
          "sci": animal.scientificName,
          "status": animal.status,
          "genus": animal.genus,
          "habitat": animal.habitat,
          "char": animal.characteristics,
          "threats": animal.threats,
          "img": animal.imagePath,
          "extra": jsonEncode(animal.extraImages),
        },
      );
      return true;
    } catch (e) {
      print('Update animal error: ${e.toString()}');
      return false;
    }
  }

  Future<bool> deleteAnimal(String id) async {
    try {
      if (_conn == null || !_conn!.connected) {
        await connect();
      }
      if (_conn == null || !_conn!.connected) return false;

      await _conn!.execute("DELETE FROM animals WHERE id = :id", {"id": id});
      return true;
    } catch (e) {
      print('Delete animal error: ${e.toString()}');
      return false;
    }
  }

  Future<bool> deleteReport(String id) async {
    if (_conn == null) await connect();
    if (_conn == null) return false;
    try {
      await _conn!.execute("DELETE FROM reports WHERE id = :id", {"id": id});
      return true;
    } catch (e) {
      print('Delete report error: ${e.toString()}');
      return false;
    }
  }

  Future<bool> insertReport(ViolationReport report) async {
    try {
      if (_conn == null || !_conn!.connected) {
        print('--- Database not connected, attempting to connect for report submission... ---');
        await connect();
      }
      
      if (_conn == null || !_conn!.connected) {
        print('!!! Cannot insert report: Database connection is not established.');
        return false;
      }

      print('--- Inserting Report ${report.code} to Database... ---');
      await _conn!.execute(
        "INSERT INTO reports (id, user_id, code, title, description, location, report_type, severity, status, evidence_count, reported_at, assigned_to, image_path) "
        "VALUES (:id, :uid, :code, :title, :desc, :location, :type, :severity, :status, :count, :reportedAt, :assigned, :img)",
        {
          "id": report.id,
          "uid": report.userId,
          "code": report.code,
          "title": report.title,
          "desc": report.description,
          "location": report.location,
          "type": report.type,
          "severity": report.severity,
          "status": report.status,
          "count": report.evidenceCount,
          "reportedAt": "${report.reportedAt.year}-${report.reportedAt.month.toString().padLeft(2, '0')}-${report.reportedAt.day.toString().padLeft(2, '0')} ${report.reportedAt.hour.toString().padLeft(2, '0')}:${report.reportedAt.minute.toString().padLeft(2, '0')}:00",
          "assigned": report.assignedTo,
          "img": report.imagePath,
        },
      );
      print('>>> Report ${report.code} inserted SUCCESSFULLY to Database! <<<');
      return true;
    } catch (e) {
      print('!!! INSERT REPORT DATABASE ERROR: ${e.toString()}');
      if (e.toString().contains('Duplicate entry')) {
        print('Tip: This report ID already exists in the database.');
      }
      return false;
    }
  }


  Future<List<String>> getFavoriteNewsIds(String userId) async {
    try {
      if (_conn == null || !_conn!.connected) await connect();
      if (_conn == null || !_conn!.connected) return [];
      
      final res = await _conn!.execute(
        "SELECT news_id FROM user_favorites WHERE user_id = :uid",
        {"uid": userId},
      );
      return res.rows.map((r) => r.colByName('news_id') ?? '').toList();
    } catch (_) {
      return [];
    }
  }

  Future<bool> toggleFavoriteDb(String userId, String newsId, bool isAlreadyFavorite) async {
    try {
      if (_conn == null || !_conn!.connected) await connect();
      if (_conn == null || !_conn!.connected) return false;
      
      if (isAlreadyFavorite) {
        await _conn!.execute(
          "DELETE FROM user_favorites WHERE user_id = :uid AND news_id = :nid",
          {"uid": userId, "nid": newsId},
        );
      } else {
        // Use IGNORE to prevent "Duplicate entry" error if already exists in DB
        await _conn!.execute(
          "INSERT IGNORE INTO user_favorites (user_id, news_id) VALUES (:uid, :nid)",
          {"uid": userId, "nid": newsId},
        );
      }
      return true;
    } catch (e) {
      print('Toggle favorite error: ${e.toString()}');
      return false;
    }
  }

  Future<bool> updateReportStatusDb(String reportId, String status) async {
    if (_conn == null) await connect();
    if (_conn == null) return false;
    try {
      await _conn!.execute(
        "UPDATE reports SET status = :status WHERE id = :id",
        {"status": status, "id": reportId},
      );
      return true;
    } catch (e) {
      print('Update report status error: ${e.toString()}');
      return false;
    }
  }

  Future<bool> updateUserProfileDb(String userId, String name, String address) async {
    if (_conn == null) await connect();
    if (_conn == null) return false;
    try {
      await _conn!.execute(
        "UPDATE users SET name = :name, address = :address WHERE id = :id",
        {"name": name, "address": address, "id": userId},
      );
      return true;
    } catch (e) {
      print('Update user profile error: ${e.toString()}');
      return false;
    }
  }

  Future<bool> updateUserAvatarDb(String userId, String avatarPath) async {
    try {
      if (_conn == null || !_conn!.connected) {
        lastError = null;
        await connect();
      }
      if (_conn == null) {
        // lastError is set inside connect()
        return false;
      }
      
      await _conn!.execute(
        "UPDATE users SET avatar_path = :path WHERE id = :id",
        {"path": avatarPath, "id": userId},
      );
      return true;
    } catch (e) {
      lastError = e.toString();
      print('Update user avatar error: ${e.toString()}');
      return false;
    }
  }

  Future<bool> deleteUser(String id) async {
    if (_conn == null) await connect();
    if (_conn == null) return false;
    try {
      await _conn!.execute("DELETE FROM users WHERE id = :id", {"id": id});
      return true;
    } catch (e) {
      print('Delete user error: ${e.toString()}');
      return false;
    }
  }

  Future<bool> updateUserRole(String id, String role) async {
    if (_conn == null) await connect();
    if (_conn == null) return false;
    try {
      await _conn!.execute(
        "UPDATE users SET role = :role WHERE id = :id",
        {"role": role, "id": id},
      );
      return true;
    } catch (e) {
      print('Update user role error: ${e.toString()}');
      return false;
    }
  }

  Future<bool> insertUser(AppUser user, String password) async {
    if (_conn == null) await connect();
    if (_conn == null) return false;
    try {
      await _conn!.execute(
        "INSERT INTO users (id, name, email, password, address, avatar_path, points, user_rank, role, main_region, report_count, photo_count, article_count) "
        "VALUES (:id, :name, :email, :password, :address, :avatar, :points, :rank, :role, :region, :reports, :photos, :articles)",
        {
          "id": user.id,
          "name": user.name,
          "email": user.email,
          "password": password,
          "address": user.address,
          "avatar": user.avatarPath,
          "points": user.points,
          "rank": user.rank,
          "role": user.role,
          "region": user.mainRegion,
          "reports": user.reportCount,
          "photos": user.photoCount,
          "articles": user.articleCount,
        },
      );
      return true;
    } catch (e) {
      print('Insert user error: ${e.toString()}');
      return false;
    }
  }
  Future<bool> checkEmailExists(String email) async {
    if (_conn == null) await connect();
    if (_conn == null) return false;
    try {
      final res = await _conn!.execute(
        "SELECT id FROM users WHERE email = :email",
        {"email": email},
      );
      return res.rows.isNotEmpty;
    } catch (e) {
      print('Check email error: ${e.toString()}');
      return false;
    }
  }

  Future<bool> resetPassword(String email, String newPassword) async {
    if (_conn == null) await connect();
    if (_conn == null) return false;
    try {
      await _conn!.execute(
        "UPDATE users SET password = :password WHERE email = :email",
        {"password": newPassword, "email": email},
      );
      return true;
    } catch (e) {
      print('Reset password error: ${e.toString()}');
      return false;
    }
  }
}
