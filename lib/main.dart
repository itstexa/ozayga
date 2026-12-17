import 'package:material_ui/material_ui.dart';
import 'domain/shared_world.dart';

void main() => runApp(const OzaygaApp());

const _ink = Color(0xff28233b);
const _purple = Color(0xff7058b5);
const _paper = Color(0xfffaf7f3);
const _muted = Color(0xff756d83);

class OzaygaApp extends StatelessWidget {
  const OzaygaApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Ozayga',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: _purple),
          scaffoldBackgroundColor: _paper,
          textTheme: const TextTheme(
            headlineMedium: TextStyle(fontWeight: FontWeight.w800, color: _ink),
            titleLarge: TextStyle(fontWeight: FontWeight.w700, color: _ink),
            bodyMedium: TextStyle(color: _ink),
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        home: const WorldScreen(),
      );
}

class WorldScreen extends StatefulWidget {
  const WorldScreen({super.key});

  @override
  State<WorldScreen> createState() => _WorldScreenState();
}

class _WorldScreenState extends State<WorldScreen> {
  final world = SharedWorld();
  final game = TicTacToe();
  final puzzle = WordPuzzle();
  final message = TextEditingController();
  final word = TextEditingController();
  final scroll = ScrollController();
  Member sender = Member.me;
  int tab = 0;

  @override
  void dispose() {
    message.dispose();
    word.dispose();
    scroll.dispose();
    super.dispose();
  }

  void notify(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  void send() {
    if (!world.send(sender, message.text)) return;
    setState(message.clear);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scroll.hasClients) {
        scroll.animateTo(scroll.position.maxScrollExtent,
            duration: const Duration(milliseconds: 180), curve: Curves.easeOut);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    world.refresh();
    return Scaffold(
      appBar: AppBar(
        backgroundColor: _paper,
        title: const Text('ozayga.', style: TextStyle(
          color: _ink, fontWeight: FontWeight.w900, fontSize: 28, letterSpacing: -1.5)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Chip(
              avatar: const Icon(Icons.local_fire_department_rounded, color: Colors.deepOrange),
              label: Text('${world.streak} gün'),
              side: BorderSide.none,
              backgroundColor: const Color(0xffffe8d7),
            ),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('YEREL DEMO · İKİ KİŞİ, TEK CİHAZ',
                      style: TextStyle(fontSize: 10, letterSpacing: 1.2, color: _muted)),
                  const SizedBox(height: 12),
                  Expanded(child: switch (tab) {
                    0 => chat(),
                    1 => games(),
                    2 => pet(),
                    _ => missions(),
                  }),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (index) => setState(() => tab = index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.chat_bubble_outline_rounded), selectedIcon: Icon(Icons.chat_bubble_rounded), label: 'Sohbet'),
          NavigationDestination(icon: Icon(Icons.sports_esports_outlined), selectedIcon: Icon(Icons.sports_esports_rounded), label: 'Oyunlar'),
          NavigationDestination(icon: Icon(Icons.pets_outlined), selectedIcon: Icon(Icons.pets_rounded), label: 'Dünyamız'),
          NavigationDestination(icon: Icon(Icons.auto_awesome_outlined), selectedIcon: Icon(Icons.auto_awesome_rounded), label: 'Görevler'),
        ],
      ),
    );
  }

  Widget heading(String title, String subtitle) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 5),
          Text(subtitle, style: const TextStyle(color: _muted)),
          const SizedBox(height: 18),
        ],
      );

  Widget panel(Widget child, {Color color = Colors.white}) => Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(24)),
        child: child,
      );

  Widget chat() => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          panel(Row(children: [
            const CircleAvatar(radius: 25, backgroundColor: Color(0xffe9e0ff),
                child: Icon(Icons.favorite_rounded, color: _purple)),
            const SizedBox(width: 12),
            const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Bizim sohbetimiz', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
              Text('Küçük anlar, büyük bağlar.', style: TextStyle(color: _muted, fontSize: 12)),
            ])),
            IconButton(tooltip: 'Oyunlara git', onPressed: () => setState(() => tab = 1),
                icon: const Icon(Icons.sports_esports_rounded)),
          ])),
          const SizedBox(height: 12),
          SegmentedButton<Member>(
            segments: const [
              ButtonSegment(value: Member.me, label: Text('Ben')),
              ButtonSegment(value: Member.partner, label: Text('Partner')),
            ],
            selected: {sender},
            onSelectionChanged: (selection) => setState(() => sender = selection.first),
          ),
          Expanded(
            child: world.messages.isEmpty
                ? const Center(child: Text('İlk mesajı gönder ve hikâyeniz başlasın.',
                    textAlign: TextAlign.center, style: TextStyle(color: _muted)))
                : ListView.builder(
                    controller: scroll,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    itemCount: world.messages.length,
                    itemBuilder: (context, index) {
                      final item = world.messages[index];
                      final own = item.sender == Member.me;
                      return Align(
                        alignment: own ? Alignment.centerRight : Alignment.centerLeft,
                        child: Container(
                          constraints: const BoxConstraints(maxWidth: 290),
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 11),
                          decoration: BoxDecoration(
                            color: own ? _purple : Colors.white,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Text(item.text, style: TextStyle(color: own ? Colors.white : _ink)),
                        ),
                      );
                    },
                  ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(children: [
              Expanded(child: TextField(
                key: const Key('chat-input'), controller: message, maxLength: 2000,
                textInputAction: TextInputAction.send, onSubmitted: (_) => send(),
                decoration: const InputDecoration(hintText: 'Bir şeyler yaz...', counterText: ''),
              )),
              const SizedBox(width: 8),
              IconButton.filled(
                tooltip: 'Gönder', onPressed: send, icon: const Icon(Icons.arrow_upward_rounded),
              ),
            ]),
          ),
        ],
      );

  Widget games() => ListView(
        children: [
          heading('Beraber oynayın', 'Sıra sizde. Küçük oyunlar, tatlı rekabet.'),
          panel(Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('01 / KLASİK', style: TextStyle(color: _purple, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Text('XOX', style: Theme.of(context).textTheme.titleLarge),
              Text(game.finished
                  ? (game.winner == null ? 'Berabere!' : '${game.winner == Member.me ? "Ben" : "Partner"} kazandı!')
                  : 'Sıra: ${game.turn == Member.me ? "Ben · X" : "Partner · O"}'),
              const SizedBox(height: 12),
              Center(child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 270),
                child: GridView.count(
                  crossAxisCount: 3, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 8, crossAxisSpacing: 8,
                  children: List.generate(9, (index) {
                    final mark = game.board[index];
                    return FilledButton.tonal(
                      key: Key('cell-$index'),
                      style: FilledButton.styleFrom(padding: EdgeInsets.zero,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                      onPressed: mark != null || game.finished ? null : () => setState(() {
                        if (game.play(index) && game.finished) world.finishGame();
                      }),
                      child: Text(mark == null ? '·' : mark == Member.me ? 'X' : 'O',
                          style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
                    );
                  }),
                ),
              )),
              TextButton(onPressed: () => setState(game.reset), child: const Text('Yeni oyun')),
            ],
          )),
          const SizedBox(height: 14),
          panel(Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('02 / KELİME', style: TextStyle(color: _purple, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Text('Karışık harfler', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 10),
              const Text(WordPuzzle.letters, style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800)),
              const Text('İpucu: Okursun, sayfaları vardır.'),
              const SizedBox(height: 12),
              TextField(controller: word, enabled: !puzzle.solved,
                  decoration: const InputDecoration(hintText: 'Kelimeyi bul', filled: true, fillColor: _paper)),
              const SizedBox(height: 8),
              FilledButton(onPressed: puzzle.solved ? null : () {
                if (puzzle.submit(word.text)) {
                  setState(world.finishGame);
                  notify('Doğru cevap!');
                } else {
                  notify('Bir daha dene.');
                }
              }, child: Text(puzzle.solved ? 'Tamamlandı' : 'Tahmin et')),
            ],
          )),
          const SizedBox(height: 16),
        ],
      );

  Widget pet() => ListView(children: [
        heading('Bizim dünyamız', 'Birlikte büyüttüğünüz küçük dostunuz.'),
        panel(Column(children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Chip(label: Text('Seviye ${world.level}')),
            Chip(avatar: const Icon(Icons.toll_rounded), label: Text('${world.coins}')),
          ]),
          const SizedBox(height: 24),
          Container(
            width: 150, height: 150,
            decoration: const BoxDecoration(color: Color(0xffe9e0ff), shape: BoxShape.circle),
            alignment: Alignment.center,
            child: const Text('🐣', style: TextStyle(fontSize: 86)),
          ),
          const SizedBox(height: 18),
          Text('Pofuduk', style: Theme.of(context).textTheme.headlineMedium),
          const Text('Ortak evcil hayvanınız'),
          const SizedBox(height: 24),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            const Text('Tokluk'),
            Text('%${world.hunger}'),
          ]),
          const SizedBox(height: 8),
          LinearProgressIndicator(value: world.hunger / 100, minHeight: 10,
              borderRadius: BorderRadius.circular(10)),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: world.coins >= 5 && world.hunger < 100 ? () {
              setState(() => world.feedPet());
            } : null,
            icon: const Icon(Icons.restaurant_rounded),
            label: const Text('Besle · 5 jeton'),
          ),
        ]), color: const Color(0xfff1ebfc)),
        const SizedBox(height: 16),
        panel(const Text('Demo: pet bakımı ve ödüller bu oturumda ortak. Zamanla acıkma ve animasyonlar sonraki aşamada.')),
      ]);

  Widget missions() => ListView(children: [
        heading('Bugünün küçük adımları', 'Beraber vakit geçir, birlikte seviye atla.'),
        panel(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('${world.completedCount}/4 görev tamamlandı', style: const TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          LinearProgressIndicator(value: world.completedCount / 4, minHeight: 8,
              borderRadius: BorderRadius.circular(8)),
          const SizedBox(height: 12),
          Text('${world.xp} XP  ·  ${world.coins} jeton  ·  ${world.streak} gün seri'),
        ]), color: const Color(0xffe9e0ff)),
        const SizedBox(height: 16),
        mission(Mission.conversation, 'Biraz sohbet edelim', '${world.messageCount.clamp(0, 3)}/3 mesaj · 20 XP', Icons.chat_rounded),
        mission(Mission.mutual, 'İki taraftan da selam', 'Karşılıklı mesajlaş · 30 XP', Icons.favorite_outline_rounded),
        mission(Mission.game, 'Oyun zamanı', 'Bir oyun bitir · 50 XP', Icons.sports_esports_rounded),
        mission(Mission.pet, 'Pofuduk acıkmış', 'Petini besle · 25 XP', Icons.pets_rounded),
      ]);

  Widget mission(Mission id, String title, String subtitle, IconData icon) {
    final done = world.completed(id);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: panel(Row(children: [
        CircleAvatar(backgroundColor: const Color(0xfff1ebfc), child: Icon(icon, color: _purple)),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
          Text(subtitle, style: const TextStyle(color: _muted, fontSize: 12)),
        ])),
        Icon(done ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
            color: done ? Colors.green : _muted),
      ])),
    );
  }
}
