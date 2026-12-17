enum Member { me, partner }

enum Mission { conversation, mutual, game, pet }

class Message {
  const Message(this.sender, this.text, this.sentAt);
  final Member sender;
  final String text;
  final DateTime sentAt;
}

class SharedWorld {
  SharedWorld({DateTime Function()? clock}) : _clock = clock ?? DateTime.now {
    _day = _date(_clock());
  }

  final DateTime Function() _clock;
  late DateTime _day;
  DateTime? _lastStreakDay;
  int _streak = 0;
  int _xp = 0;
  int _coins = 30;
  int _hunger = 55;
  final List<Message> _messages = [];
  final Map<Member, int> _dailyMessages = {};
  final Set<Mission> _completed = {};

  static DateTime _date(DateTime value) =>
      DateTime.utc(value.year, value.month, value.day);

  List<Message> get messages => List.unmodifiable(_messages);
  int get xp => _xp;
  int get coins => _coins;
  int get hunger => _hunger;
  int get level => 1 + _xp ~/ 100;
  int get messageCount {
    refresh();
    return _dailyMessages.values.fold(0, (sum, count) => sum + count);
  }

  int get streak {
    refresh();
    return _streak;
  }

  bool completed(Mission mission) {
    refresh();
    return _completed.contains(mission);
  }

  int get completedCount {
    refresh();
    return _completed.length;
  }

  void refresh() {
    final today = _date(_clock());
    if (today != _day) {
      _day = today;
      _dailyMessages.clear();
      _completed.clear();
    }
    final last = _lastStreakDay;
    if (last != null && today.difference(last).inDays > 1) {
      _streak = 0;
    }
  }

  bool send(Member sender, String rawText) {
    refresh();
    final text = rawText.trim();
    if (text.isEmpty || text.length > 2000) return false;
    _messages.add(Message(sender, text, _clock()));
    _dailyMessages.update(sender, (value) => value + 1, ifAbsent: () => 1);
    if (messageCount >= 3) _award(Mission.conversation, 20, 5);
    if (_dailyMessages.length == Member.values.length) {
      _award(Mission.mutual, 30, 10);
      if (_lastStreakDay != _day) {
        final previous = _lastStreakDay;
        _streak = previous != null && _day.difference(previous).inDays == 1
            ? _streak + 1
            : 1;
        _lastStreakDay = _day;
      }
    }
    return true;
  }

  void finishGame() {
    refresh();
    _award(Mission.game, 50, 15);
  }

  bool feedPet() {
    refresh();
    if (_coins < 5 || _hunger == 100) return false;
    _coins -= 5;
    _hunger = (_hunger + 20).clamp(0, 100).toInt();
    _award(Mission.pet, 25, 0);
    return true;
  }

  void _award(Mission mission, int xp, int coins) {
    if (!_completed.add(mission)) return;
    _xp += xp;
    _coins += coins;
  }
}

class TicTacToe {
  final List<Member?> _board = List<Member?>.filled(9, null);
  Member _turn = Member.me;

  static const _lines = <List<int>>[
    [0, 1, 2], [3, 4, 5], [6, 7, 8],
    [0, 3, 6], [1, 4, 7], [2, 5, 8],
    [0, 4, 8], [2, 4, 6],
  ];

  List<Member?> get board => List.unmodifiable(_board);
  Member get turn => _turn;
  Member? get winner {
    for (final line in _lines) {
      final first = _board[line.first];
      if (first != null && line.every((index) => _board[index] == first)) {
        return first;
      }
    }
    return null;
  }

  bool get finished => winner != null || _board.every((cell) => cell != null);

  bool play(int index) {
    if (index < 0 || index >= _board.length || finished || _board[index] != null) {
      return false;
    }
    _board[index] = _turn;
    _turn = _turn == Member.me ? Member.partner : Member.me;
    return true;
  }

  void reset() {
    _board.fillRange(0, _board.length, null);
    _turn = Member.me;
  }
}

class WordPuzzle {
  static const letters = 'P A T K İ';
  static const answer = 'kitap';
  bool _solved = false;
  bool get solved => _solved;

  bool submit(String guess) {
    if (_solved) return false;
    final normalized = guess.trim().replaceAll('İ', 'i').replaceAll('I', 'ı').toLowerCase();
    if (normalized != answer) return false;
    _solved = true;
    return true;
  }
}
