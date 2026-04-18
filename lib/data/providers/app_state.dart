import 'package:flutter/foundation.dart';
import '../models/models.dart';
import '../services/database_service.dart';

class AppState extends ChangeNotifier {
  // Current user
  AppUser? _currentUser;
  AppUser? get currentUser => _currentUser;

  bool _isAdmin = false;
  bool get isAdmin => _isAdmin;

  bool _isInitialized = false;
  bool get isInitialized => _isInitialized;

  int _bottomNavIndex = 0;
  int get bottomNavIndex => _bottomNavIndex;

  // Animals
  List<Animal> _animals = [];
  List<Animal> get animals => _animals;

  // News
  List<NewsItem> _news = [];
  List<NewsItem> get news => _news;

  // Reports
  List<ViolationReport> _reports = [];
  List<ViolationReport> get reports => _reports;

  // Users (admin)
  List<AppUser> _users = [];
  List<AppUser> get users => _users;

  // Quizzes
  List<QuizQuestion> _quizQuestions = [];
  List<QuizQuestion> get quizQuestions => _quizQuestions;

  // Events
  List<VolunteerEvent> _events = [];
  List<VolunteerEvent> get events => _events;

  // Goals
  List<Map<String, dynamic>> _weeklyGoals = [];
  List<Map<String, dynamic>> get weeklyGoals => _weeklyGoals;

  // Admin Search
  String _adminAnimalSearch = '';
  String get adminAnimalSearch => _adminAnimalSearch;
  void setAdminAnimalSearch(String v) {
    _adminAnimalSearch = v;
    notifyListeners();
  }

  String _adminReportSearch = '';
  String get adminReportSearch => _adminReportSearch;
  void setAdminReportSearch(String v) {
    _adminReportSearch = v;
    notifyListeners();
  }

  // Search History
  List<String> _animalSearchHistory = ['Hổ', 'Voi', 'Sơn La', 'Tê giác'];
  List<String> _newsSearchHistory = ['Voi Tây Nguyên', 'Sao La tại Quảng Nam'];
  
  List<String> get animalSearchHistory => _animalSearchHistory;
  List<String> get newsSearchHistory => _newsSearchHistory;

  void addAnimalSearch(String query) {
    if (query.isEmpty) return;
    _animalSearchHistory.remove(query);
    _animalSearchHistory.insert(0, query);
    if (_animalSearchHistory.length > 10) _animalSearchHistory.removeLast();
    notifyListeners();
  }

  void removeAnimalSearch(String query) {
    _animalSearchHistory.remove(query);
    notifyListeners();
  }

  void addNewsSearch(String query) {
    if (query.isEmpty) return;
    _newsSearchHistory.remove(query);
    _newsSearchHistory.insert(0, query);
    if (_newsSearchHistory.length > 10) _newsSearchHistory.removeLast();
    notifyListeners();
  }

  void removeNewsSearch(String query) {
    _newsSearchHistory.remove(query);
    notifyListeners();
  }

  Future<void> init() async {
    if (_isInitialized) return;
    print('>>> PawtechApp Initialization Started <<<');
    try {
      print('>>> Attempting to connect to Database (3s Timeout)... <<<');
      // Use a timeout and a try-catch to prevent mysql_client from crashing the whole boot sequence
      await DatabaseService().connect().timeout(
        const Duration(seconds: 3),
        onTimeout: () {
          print('!!! Database connection TIMEOUT (3s). Proceeding with Offline/Mock data.');
        },
      ).catchError((e) {
        print('!!! Database connection CRASHED or FAILED: $e. Proceeding with Offline/Mock data.');
      });
      
      print('>>> Loading data (Database or Local)... <<<');
      await _loadDataFromDb();
      print('>>> Data load finished. <<<');
      
      _isInitialized = true;
      print('>>> pawtechApp Initialization SUCCESS! notifying listeners... <<<');
      notifyListeners();
    } catch (e, stack) {
      print('!!! AppState fatal initialization error: $e');
      print('Stacktrace: $stack');
      _isInitialized = true; // Still mark as initialized to allow app to show content
      notifyListeners();
    }
  }

  void login(AppUser user, bool asAdmin) {
    _isAdmin = asAdmin;
    _currentUser = user;
    notifyListeners();
    _loadUserFavorites();
    refreshData(); // Sync database state after login
  }

  void logout() {
    _currentUser = null;
    _isAdmin = false;
    for (var n in _news) { n.isFavorite = false; }
    notifyListeners();
  }

  void setBottomNav(int index) {
    _bottomNavIndex = index;
    notifyListeners();
  }

  Future<void> _loadUserFavorites() async {
    if (_currentUser == null) return;
    try {
      final favIds = await DatabaseService().getFavoriteNewsIds(_currentUser!.id);
      for (var n in _news) {
        n.isFavorite = favIds.contains(n.id);
      }
      // Delay notification to next frame to avoid conflict with navigation/build
      Future.microtask(() => notifyListeners());
    } catch (e) {
      print('Load favorites error: \$e');
    }
  }

  Future<void> toggleFavorite(String newsId) async {
    final idx = _news.indexWhere((n) => n.id == newsId);
    if (idx != -1) {
      final oldFav = _news[idx].isFavorite;
      _news[idx].isFavorite = !oldFav;
      notifyListeners();

      if (_currentUser != null) {
        final success = await DatabaseService().toggleFavoriteDb(_currentUser!.id, newsId, oldFav);
        if (!success) {
          // Revert on failure
          _news[idx].isFavorite = oldFav;
          notifyListeners();
        }
      }
    }
  }

  Future<void> updateReportStatus(String reportId, String newStatus) async {
    final idx = _reports.indexWhere((r) => r.id == reportId);
    if (idx != -1) {
      final oldStatus = _reports[idx].status;
      _reports[idx].status = newStatus;
      notifyListeners();
      
      final success = await DatabaseService().updateReportStatusDb(reportId, newStatus);
      if (!success) {
        _reports[idx].status = oldStatus;
        notifyListeners();
      }
    }
  }

  Future<bool> updateProfile(String name, String address) async {
    if (_currentUser == null) return false;
    
    final success = await DatabaseService().updateUserProfileDb(_currentUser!.id, name, address);
    if (success) {
      _currentUser = _currentUser!.copyWith(name: name, address: address);
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<bool> updateAvatar(String path) async {
    if (_currentUser == null) return false;
    
    print('DEBUG: Starting updateAvatar for user ${_currentUser!.id} with path: $path');
    
    // Attempt database update
    final dbSuccess = await DatabaseService().updateUserAvatarDb(_currentUser!.id, path);
    
    // Always update local state for the session so user sees the change
    _currentUser = _currentUser!.copyWith(avatarPath: path);
    
    // Also update in the users list (for leaderboard etc.)
    final userIdx = _users.indexWhere((u) => u.id == _currentUser!.id);
    if (userIdx != -1) {
      print('DEBUG: Found user at index $userIdx in _users list. Updating...');
      _users[userIdx] = _users[userIdx].copyWith(avatarPath: path);
    } else {
      print('DEBUG: User NOT found in _users list. Total users: ${_users.length}');
    }
    
    notifyListeners();
    
    return dbSuccess;
  }

  void toggleGoal(int index) {
    _weeklyGoals[index]['checked'] = !_weeklyGoals[index]['checked'];
    notifyListeners();
  }

  Future<bool> addAnimal(Animal animal) async {
    final success = await DatabaseService().insertAnimal(animal);
    if (success) {
      _animals = [animal, ..._animals];
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<bool> updateAnimal(Animal animal) async {
    final success = await DatabaseService().updateAnimal(animal);
    if (success) {
      final idx = _animals.indexWhere((a) => a.id == animal.id);
      if (idx != -1) {
        _animals[idx] = animal;
        notifyListeners();
      }
      return true;
    }
    return false;
  }

  Future<bool> deleteAnimal(String id) async {
    final success = await DatabaseService().deleteAnimal(id);
    if (success) {
      _animals.removeWhere((a) => a.id == id);
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<bool> addNews(NewsItem item) async {
    final success = await DatabaseService().insertNews(item);
    if (success) {
      _news = [item, ..._news];
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<bool> addReport(ViolationReport report) async {
    // Attempt database insert
    final dbSuccess = await DatabaseService().insertReport(report);
    
    // Even if database fails, we add to local list for the current session 
    // to give user immediate feedback and allow "Offline demo" feel.
    if (!_reports.any((r) => r.id == report.id)) {
      _reports = [report, ..._reports];
      notifyListeners();
    }
    
    return dbSuccess;
  }

  Future<bool> deleteReport(String id) async {
    final success = await DatabaseService().deleteReport(id);
    if (success) {
      _reports.removeWhere((r) => r.id == id);
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<bool> deleteUser(String id) async {
    final success = await DatabaseService().deleteUser(id);
    if (success) {
      _users.removeWhere((u) => u.id == id);
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<bool> changeUserRole(String id, String role) async {
    final success = await DatabaseService().updateUserRole(id, role);
    if (success) {
      final idx = _users.indexWhere((u) => u.id == id);
      if (idx != -1) {
        _users[idx] = _users[idx].copyWith(role: role);
        notifyListeners();
      }
      return true;
    }
    return false;
  }

  Future<bool> addUser(AppUser user, String password) async {
    final success = await DatabaseService().insertUser(user, password);
    if (success) {
      _users = [user, ..._users];
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<void> refreshData() async {
    await _loadDataFromDb();
    notifyListeners();
  }

  Future<void> _loadDataFromDb() async {
    print('--- Starting Data Load from DB ---');
    try {
      final db = DatabaseService();
      
      // Parallel fetch using Future.wait
      final results = await Future.wait([
        db.getAnimals(),
        db.getNews(),
        db.getReports(),
        db.getUsers(),
        db.getEvents(),
      ]);

      _animals = results[0] as List<Animal>;
      _news = results[1] as List<NewsItem>;
      _reports = results[2] as List<ViolationReport>;
      _users = results[3] as List<AppUser>;
      _events = results[4] as List<VolunteerEvent>;

      // Fallback to mock data if empty
      if (_animals.isEmpty) {
        _animals = [
          const Animal(
            id: 'a1',
            name: 'Sư tử',
            scientificName: 'Panthera leo',
            status: 'Sắp nguy cấp (VU)',
            genus: 'Panthera',
            habitat: 'Đồng cỏ, thảo nguyên',
            characteristics: 'Loài mèo lớn nhất, sống theo bầy đàn.',
            threats: 'Mất môi trường sống, săn bắn.',
            imagePath: 'img/sutu.png',
          ),
          const Animal(
            id: 'a2',
            name: 'Voọc chà chân nâu',
            scientificName: 'Pygathrix nemaeus',
            status: 'Cực kỳ nguy cấp (CR)',
            genus: 'Pygathrix',
            habitat: 'Rừng nhiệt đới',
            characteristics: 'Bộ lông 5 màu rực rỡ, được mệnh danh là Nữ hoàng linh trưởng.',
            threats: 'Săn bắn, phá rừng.',
            imagePath: 'img/vooc.png',
          ),
          const Animal(
            id: 'a3',
            name: 'Hổ AMUR',
            scientificName: 'Panthera tigris altaica',
            status: 'Nguy cấp (EN)',
            genus: 'Panthera',
            habitat: 'Rừng lá rộng hỗn hợp',
            characteristics: 'Cơ thể to lớn, bộ lông dày chịu lạnh tốt.',
            threats: 'Săn trộm, mất nguồn thức ăn.',
            imagePath: 'img/pexels-lisa-yakurim-40702902-33054400.jpg',
          ),
          const Animal(
            id: 'a4',
            name: 'Khỉ mặt đỏ',
            scientificName: 'Macaca arctoides',
            status: 'Sắp nguy cấp (VU)',
            genus: 'Macaca',
            habitat: 'Rừng lá rộng',
            characteristics: 'Khuôn mặt đỏ rực rỡ, đuôi ngắn.',
            threats: 'Săn bắt làm thuốc.',
            imagePath: 'img/khimatdo.png',
          ),
          const Animal(
            id: 'a5',
            name: 'Culi nhỏ',
            scientificName: 'Nycticebus pygmaeus',
            status: 'Nguy cấp (EN)',
            genus: 'Nycticebus',
            habitat: 'Rừng tre nứa, rừng thường xanh',
            characteristics: 'Kích thước nhỏ, mắt to, di chuyển chậm.',
            threats: 'Mua bán thú cưng trái phép.',
            imagePath: 'img/culinho.png',
          ),
        ];
      }

      print('Loaded ${_animals.length} animals, ${_news.length} news, ${_reports.length} reports, ${_users.length} users, ${_events.length} events');
    } catch (e) {
      print('!!! ERROR loading data from database: $e');
    }
    print('--- Data Load Completed ---');
    
    // Hardcode quiz and weekly goals as mock if they aren't generated in script
    _quizQuestions = [
      const QuizQuestion(
        id: '1',
        question: 'Câu hỏi 1: Đâu là loài linh trưởng quý hiếm được gọi là "Nữ hoàng linh trưởng" tại Việt Nam?',
        options: ['Vượn đen má trắng', 'Voọc chà', 'Khỉ mặt đỏ', 'Culi nhỏ'],
        correctIndex: 1,
        optionImages: [
          'img/vuon.png',
          'img/vooc.png',
          'img/khimatdo.png',
          'img/culinho.png',
        ],
      ),
      const QuizQuestion(
        id: '2',
        question: 'Câu hỏi 2: Loài động vật nào được mệnh danh là "Chúa sơn lâm"?',
        options: ['Hổ AMUR', 'Gấu Ngựa', 'Sư Tử', 'Báo Gấm'],
        correctIndex: 0,
        optionImages: [
          'img/pexels-lisa-yakurim-40702902-33054400.jpg',
          'img/pexels-nikhil-patle-274853263-13021306.jpg',
          'img/pexels-ardit-mbrati-216809103-29224808.jpg',
          'img/lion_hero.png',
        ],
      ),
      const QuizQuestion(
        id: '3',
        question: 'Câu hỏi 7: Đâu loài Hổ được bảo tồn ở Việt Nam?',
        options: ['Hổ Amur', 'Hổ Đông Dương', 'Hổ Trắng', 'Hổ Java'],
        correctIndex: 1,
        optionImages: [
          'img/pexels-lisa-yakurim-40702902-33054400.jpg',
          'img/pexels-lisa-yakurim-40702902-33054400.jpg',
          'img/pexels-lisa-yakurim-40702902-33054400.jpg',
          'img/pexels-lisa-yakurim-40702902-33054400.jpg',
        ],
      ),
    ];

    _weeklyGoals = [
      {'text': 'Không mua sản phẩm từ động vật hoang dã', 'checked': true},
      {'text': 'Không sử dụng ống hút nhựa trong tuần này', 'checked': true},
      {'text': 'Đọc 1 bài viết mỗi ngày về bảo vệ môi trường/động vật', 'checked': true},
      {'text': 'Tham gia 1 cuộc thảo luận trong nhóm bảo vệ động vật', 'checked': false},
      {'text': 'Đăng ký tham gia 1 nhóm bảo tồn hoặc sự kiện gây quỹ', 'checked': true},
      {'text': 'Tắt điện, điều hòa khi không cần thiết', 'checked': true},
      {'text': 'Mời 1 người bạn cùng thực hiện 1 hành động tích cực', 'checked': true},
    ];

    notifyListeners();
  }
}
