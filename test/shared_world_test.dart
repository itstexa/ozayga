import 'package:flutter_test/flutter_test.dart';
import 'package:ozayga/domain/shared_world.dart';

void main() {
  test('empty messages do not count and missions pay once per day', () {
    final world = SharedWorld();
    expect(world.send(Member.me, '  '), isFalse);
    expect(world.send(Member.me, List.filled(2001, 'a').join()), isFalse);
    expect(world.messageCount, 0);
    world.send(Member.me, 'Selam');
    world.send(Member.partner, 'Merhaba');
    world.send(Member.me, 'Nasılsın?');
    expect(world.completed(Mission.conversation), isTrue);
    expect(world.completed(Mission.mutual), isTrue);
    expect(world.streak, 1);
    expect(world.xp, 50);
    world.send(Member.partner, 'İyiyim');
    expect(world.xp, 50);
    expect(world.coins, 45);
  });

  test('streak requires both participants and resets after a missed day', () {
    var now = DateTime(2026, 12, 18);
    final world = SharedWorld(clock: () => now);
    world.send(Member.me, 'a');
    expect(world.streak, 0);
    world.send(Member.partner, 'b');
    expect(world.streak, 1);
    now = DateTime(2026, 12, 19);
    expect(world.completedCount, 0);
    world.send(Member.me, 'a');
    expect(world.streak, 1);
    world.send(Member.partner, 'b');
    expect(world.streak, 2);
    now = DateTime(2026, 12, 21);
    expect(world.streak, 0);
    world.send(Member.me, 'a');
    world.send(Member.partner, 'b');
    expect(world.streak, 1);
  });

  test('pet feeding spends coins, caps hunger and awards once', () {
    final world = SharedWorld();
    expect(world.feedPet(), isTrue);
    expect(world.feedPet(), isTrue);
    expect(world.feedPet(), isTrue);
    expect(world.feedPet(), isFalse);
    expect(world.hunger, 100);
    expect(world.coins, 15);
    expect(world.xp, 25);
  });

  test('game mission reward is idempotent', () {
    final world = SharedWorld();
    world.finishGame();
    world.finishGame();
    expect(world.xp, 50);
    expect(world.coins, 45);
  });

  test('tic-tac-toe enforces turns and terminal state', () {
    final game = TicTacToe();
    expect(game.play(-1), isFalse);
    expect(game.play(0), isTrue);
    expect(game.play(0), isFalse);
    expect(game.turn, Member.partner);
    for (final move in [3, 1, 4, 2]) {
      expect(game.play(move), isTrue);
    }
    expect(game.winner, Member.me);
    expect(game.finished, isTrue);
    expect(game.play(8), isFalse);
    game.reset();
    expect(game.board.every((cell) => cell == null), isTrue);
    expect(game.turn, Member.me);
  });

  test('tic-tac-toe recognizes a draw', () {
    final game = TicTacToe();
    for (final move in [0, 1, 2, 4, 3, 5, 7, 6, 8]) {
      expect(game.play(move), isTrue);
    }
    expect(game.finished, isTrue);
    expect(game.winner, isNull);
  });

  test('word puzzle accepts Turkish uppercase and only solves once', () {
    final puzzle = WordPuzzle();
    expect(puzzle.submit('masa'), isFalse);
    expect(puzzle.submit(' KİTAP '), isTrue);
    expect(puzzle.solved, isTrue);
    expect(puzzle.submit('kitap'), isFalse);
  });
}
