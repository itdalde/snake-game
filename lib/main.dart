import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flame/game.dart';
import 'package:flame/components.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum Direction { up, down, left, right }
enum GameState { start, playing, gameOver }

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final game = SnakeGame();
    return MaterialApp(
      home: Scaffold(
        body: GestureDetector(
          onVerticalDragEnd: (details) {
            if (game.gameState == GameState.playing) {
              if (details.primaryVelocity! > 0) {
                game.changeDirection(Direction.down);
              } else {
                game.changeDirection(Direction.up);
              }
            }
          },
          onHorizontalDragEnd: (details) {
            if (game.gameState == GameState.playing) {
              if (details.primaryVelocity! > 0) {
                game.changeDirection(Direction.right);
              } else {
                game.changeDirection(Direction.left);
              }
            }
          },
          child: GameWidget(
            game: game,
            overlayBuilderMap: {
              'start': (context, game) => StartOverlay(game as SnakeGame),
              'gameOver': (context, game) => GameOverOverlay(game as SnakeGame),
            },
          ),
        ),
      ),
    );
  }
}

class SnakeGame extends FlameGame {
  static const int gridSize = 20;
  static const double cellSize = 20.0;
  late List<Vector2> snake;
  late Vector2 food;
  Direction direction = Direction.right;
  double moveTimer = 0;
  double moveInterval = 0.2;
  int score = 0;
  int highScore = 0;
  GameState gameState = GameState.start;
  late SharedPreferences prefs;
  Random random = Random();

  @override
  Future<void> onLoad() async {
    prefs = await SharedPreferences.getInstance();
    highScore = prefs.getInt('highScore') ?? 0;
    size = Vector2(gridSize * cellSize, gridSize * cellSize);
    snake = [Vector2(10, 10)];
    spawnFood();
    overlays.add('start');
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (gameState == GameState.playing) {
      moveTimer += dt;
      if (moveTimer >= moveInterval) {
        moveTimer = 0;
        moveSnake();
        checkCollisions();
      }
    }
  }

  void moveSnake() {
    Vector2 head = snake.first;
    Vector2 newHead;
    switch (direction) {
      case Direction.up:
        newHead = Vector2(head.x, head.y - 1);
        break;
      case Direction.down:
        newHead = Vector2(head.x, head.y + 1);
        break;
      case Direction.left:
        newHead = Vector2(head.x - 1, head.y);
        break;
      case Direction.right:
        newHead = Vector2(head.x + 1, head.y);
        break;
    }
    snake.insert(0, newHead);
    if (newHead == food) {
      score++;
      if (score > highScore) {
        highScore = score;
        prefs.setInt('highScore', highScore);
      }
      spawnFood();
      moveInterval = max(0.1, moveInterval - 0.01);
    } else {
      snake.removeLast();
    }
  }

  void checkCollisions() {
    Vector2 head = snake.first;
    if (head.x < 0 || head.x >= gridSize || head.y < 0 || head.y >= gridSize ||
        snake.skip(1).contains(head)) {
      gameState = GameState.gameOver;
      overlays.add('gameOver');
    }
  }

  void spawnFood() {
    do {
      food = Vector2(random.nextInt(gridSize).toDouble(), random.nextInt(gridSize).toDouble());
    } while (snake.contains(food));
  }

  void changeDirection(Direction newDirection) {
    if ((direction == Direction.up && newDirection != Direction.down) ||
        (direction == Direction.down && newDirection != Direction.up) ||
        (direction == Direction.left && newDirection != Direction.right) ||
        (direction == Direction.right && newDirection != Direction.left)) {
      direction = newDirection;
    }
  }

  void startGame() {
    snake = [Vector2(10, 10)];
    direction = Direction.right;
    score = 0;
    moveTimer = 0;
    moveInterval = 0.2;
    gameState = GameState.playing;
    spawnFood();
  }

  void restartGame() {
    gameState = GameState.start;
    overlays.remove('gameOver');
    overlays.add('start');
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    if (gameState == GameState.playing) {
      // Draw grid
      Paint gridPaint = Paint()..color = Colors.grey..style = PaintingStyle.stroke;
      for (int i = 0; i <= gridSize; i++) {
        canvas.drawLine(Offset(i * cellSize, 0), Offset(i * cellSize, size.y), gridPaint);
        canvas.drawLine(Offset(0, i * cellSize), Offset(size.x, i * cellSize), gridPaint);
      }
      // Draw snake
      Paint snakePaint = Paint()..color = Colors.green;
      for (Vector2 segment in snake.skip(1)) {
        canvas.drawRect(Rect.fromLTWH(segment.x * cellSize, segment.y * cellSize, cellSize, cellSize), snakePaint);
      }
      Paint headPaint = Paint()..color = Colors.darkGreen;
      canvas.drawRect(Rect.fromLTWH(snake.first.x * cellSize, snake.first.y * cellSize, cellSize, cellSize), headPaint);
      // Draw food
      Paint foodPaint = Paint()..color = Colors.red;
      canvas.drawRect(Rect.fromLTWH(food.x * cellSize, food.y * cellSize, cellSize, cellSize), foodPaint);
      // Draw score
      TextPainter scorePainter = TextPainter(
        text: TextSpan(text: 'Score: $score', style: const TextStyle(color: Colors.white, fontSize: 16)),
        textDirection: TextDirection.ltr,
      )..layout();
      scorePainter.paint(canvas, const Offset(10, 10));
    }
  }
}

class StartOverlay extends StatelessWidget {
  final SnakeGame game;
  const StartOverlay(this.game, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withOpacity(0.8),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Snake Game',
              style: TextStyle(fontSize: 32, color: Colors.white, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                game.startGame();
                game.overlays.remove('start');
              },
              child: const Text('Play'),
            ),
          ],
        ),
      ),
    );
  }
}

class GameOverOverlay extends StatelessWidget {
  final SnakeGame game;
  const GameOverOverlay(this.game, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withOpacity(0.8),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Game Over',
              style: TextStyle(fontSize: 32, color: Colors.white, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Text(
              'Score: ${game.score}',
              style: const TextStyle(fontSize: 24, color: Colors.white),
            ),
            Text(
              'High Score: ${game.highScore}',
              style: const TextStyle(fontSize: 24, color: Colors.white),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                game.restartGame();
              },
              child: const Text('Restart'),
            ),
          ],
        ),
      ),
    );
  }
}