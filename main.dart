
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const DuniyaConnectApp());
}

const navy = Color(0xFF09264B);
const blue = Color(0xFF1677F2);
const green = Color(0xFF20C878);
const pale = Color(0xFFF3F7FC);

class DuniyaConnectApp extends StatelessWidget {
  const DuniyaConnectApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DUNIYA CONNECT 6 IN 1',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: blue),
        scaffoldBackgroundColor: pale,
        appBarTheme: const AppBarTheme(
          backgroundColor: navy,
          foregroundColor: Colors.white,
        ),
      ),
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasData) return const MainShell();
        return const AuthPage();
      },
    );
  }
}

// LOGIN, REGISTER AND FORGOT PASSWORD
class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();

  bool _isRegister = true;
  bool _hidePassword = true;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _submit() async {
    if (_busy || !_formKey.currentState!.validate()) return;

    setState(() => _busy = true);

    try {
      final auth = FirebaseAuth.instance;
      final email = _email.text.trim();

      if (_isRegister) {
        final credential =
            await auth.createUserWithEmailAndPassword(
          email: email,
          password: _password.text,
        );

        await credential.user?.updateDisplayName(
          _name.text.trim(),
        );
        await credential.user?.sendEmailVerification();

        if (!mounted) return;
        _showMessage(
          'An ƙirƙiri account. Duba imel ɗinka don tabbatarwa.',
        );
      } else {
        await auth.signInWithEmailAndPassword(
          email: email,
          password: _password.text,
        );
      }
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      final message = switch (e.code) {
        'email-already-in-use' =>
          'An riga an yi rajista da wannan imel.',
        'invalid-email' => 'Imel ɗin bai dace ba.',
        'weak-password' =>
          'Ka zaɓi kalmar sirri mai ƙarfi.',
        'user-not-found' ||
        'wrong-password' ||
        'invalid-credential' =>
          'Imel ko kalmar sirri ba daidai ba ce.',
        'network-request-failed' =>
          'Matsalar intanet. Ka sake gwadawa.',
        'too-many-requests' =>
          'An yi ƙoƙari da yawa. Ka ɗan jira.',
        'operation-not-allowed' =>
          'Ba a kunna Email/Password a Firebase ba.',
        _ => e.message ?? 'An samu kuskure.',
      };

      _showMessage(message);
    } catch (_) {
      if (mounted) {
        _showMessage('Ba a iya kammala aikin ba.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  // FORGOT PASSWORD
  Future<void> _resetPassword() async {
    final email = _email.text.trim();

    if (!RegExp(
      r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
    ).hasMatch(email)) {
      _showMessage('Da farko shigar da imel ɗinka daidai.');
      return;
    }

    if (_busy) return;
    setState(() => _busy = true);

    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(
        email: email,
      );

      if (!mounted) return;

      _showMessage(
        'An aika saƙon sauya kalmar sirri. '
        'Duba Gmail ɗinka, har da Spam.',
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      _showMessage(
        e.message ?? 'An samu matsala. Ka sake gwadawa.',
      );
    } catch (_) {
      if (mounted) {
        _showMessage('Ba a iya aika saƙon ba. Ka sake gwadawa.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Card(
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const CircleAvatar(
                          radius: 38,
                          backgroundColor: navy,
                          child: Icon(
                            Icons.public,
                            color: green,
                            size: 48,
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'DUNIYA CONNECT',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.w900,
                            color: navy,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _isRegister
                              ? 'Ƙirƙiri sabon account ɗinka'
                              : 'Barka da dawowa!',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 24),

                        if (_isRegister) ...[
                          TextFormField(
                            controller: _name,
                            decoration: const InputDecoration(
                              labelText: 'Suna',
                              prefixIcon: Icon(Icons.person),
                              border: OutlineInputBorder(),
                            ),
                            validator: (value) {
                              if (_isRegister &&
                                  (value == null ||
                                      value.trim().isEmpty)) {
                                return 'Shigar da sunanka.';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 14),
                        ],

                        TextFormField(
                          controller: _email,
                          keyboardType:
                              TextInputType.emailAddress,
                          decoration: const InputDecoration(
                            labelText: 'Imel',
                            prefixIcon: Icon(Icons.email),
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            final email = value?.trim() ?? '';
                            if (!RegExp(
                              r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                            ).hasMatch(email)) {
                              return 'Shigar da imel mai kyau.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),

                        TextFormField(
                          controller: _password,
                          obscureText: _hidePassword,
                          decoration: InputDecoration(
                            labelText: 'Kalmar sirri',
                            prefixIcon:
                                const Icon(Icons.lock),
                            border: const OutlineInputBorder(),
                            suffixIcon: IconButton(
                              onPressed: () => setState(
                                () => _hidePassword =
                                    !_hidePassword,
                              ),
                              icon: Icon(
                                _hidePassword
                                    ? Icons.visibility
                                    : Icons.visibility_off,
                              ),
                            ),
                          ),
                          validator: (value) {
                            if (value == null ||
                                value.length < 6) {
                              return 'Aƙalla haruffa 6 ake buƙata.';
                            }
                            return null;
                          },
                        ),

                        if (!_isRegister) ...[
                          const SizedBox(height: 4),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed:
                                  _busy ? null : _resetPassword,
                              child: const Text(
                                'Ka manta kalmar sirri?',
                              ),
                            ),
                          ),
                        ],

                        const SizedBox(height: 12),
                        SizedBox(
                          height: 52,
                          child: FilledButton(
                            onPressed: _busy ? null : _submit,
                            style: FilledButton.styleFrom(
                              backgroundColor: blue,
                            ),
                            child: _busy
                                ? const SizedBox(
                                    height: 22,
                                    width: 22,
                                    child:
                                        CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Text(
                                    _isRegister
                                        ? 'Ƙirƙiri Account'
                                        : 'Shiga',
                                  ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextButton(
                          onPressed: _busy
                              ? null
                              : () {
                                  setState(() {
                                    _isRegister = !_isRegister;
                                    _formKey.currentState?.reset();
                                    _password.clear();
                                  });
                                },
                          child: Text(
                            _isRegister
                                ? 'Kana da account? Shiga'
                                : 'Ba ka da account? Yi rajista',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// MAIN NAVIGATION
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int index = 0;

  final labels = const [
    'Home',
    'Videos',
    'Messages',
    'Groups',
    'Wallet',
    'Market',
    'Services',
    'Profile',
  ];

  final icons = const [
    Icons.home,
    Icons.play_circle_fill,
    Icons.chat,
    Icons.groups,
    Icons.account_balance_wallet,
    Icons.storefront,
    Icons.apps,
    Icons.person,
  ];

  final pages = const [
    FeedPage(),
    VideosPage(),
    MessagesPage(),
    GroupsPage(),
    WalletPage(),
    MarketPage(),
    ServicesPage(),
    ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.of(context).size.width >= 760;

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.public, color: green, size: 30),
            SizedBox(width: 8),
            Text(
              'DUNIYA CONNECT',
              style: TextStyle(fontWeight: FontWeight.w900),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Search',
            onPressed: () =>
                ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Bincike zai zo nan gaba.'),
              ),
            ),
            icon: const Icon(Icons.search),
          ),
          IconButton(
            tooltip: 'Fita',
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Row(
        children: [
          if (wide)
            NavigationRail(
              selectedIndex: index,
              onDestinationSelected: (value) {
                setState(() => index = value);
              },
              labelType: NavigationRailLabelType.all,
              destinations: List.generate(
                labels.length,
                (i) => NavigationRailDestination(
                  icon: Icon(icons[i]),
                  label: Text(labels[i]),
                ),
              ),
            ),
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 850),
                child: pages[index],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              selectedIndex: index,
              onDestinationSelected: (value) {
                setState(() => index = value);
              },
              destinations: List.generate(
                labels.length,
                (i) => NavigationDestination(
                  icon: Icon(icons[i]),
                  label: labels[i],
                ),
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () =>
            ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Ƙirƙirar post za ta zo nan gaba.'),
          ),
        ),
        icon: const Icon(Icons.add),
        label: const Text('Create'),
      ),
    );
  }
}

// HOME PAGE
class FeedPage extends StatelessWidget {
  const FeedPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: const [
        _WelcomeBanner(),
        SizedBox(height: 16),
        PostCard(
          name: 'Aisha Musa',
          text: 'Sannu duniya! Barka da zuwa DUNIYA CONNECT 🌍',
          icon: Icons.landscape,
        ),
        PostCard(
          name: 'Usman Bello',
          text: 'Mu haɗu, mu koya, mu bunƙasa tare. 💚',
          icon: Icons.lightbulb,
        ),
      ],
    );
  }
}

class _WelcomeBanner extends StatelessWidget {
  const _WelcomeBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          colors: [navy, blue],
        ),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'HAƊIN KAI A DUNIYA 🌍',
            style: TextStyle(
              color: green,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 10),
          Text(
            'Duk abin da kake so, a wuri guda!',
            style: TextStyle(
              color: Colors.white,
              fontSize: 25,
              fontWeight: FontWeight.w900,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Sada zumunta • Saƙonni • Bidiyo • Kasuwanci',
            style: TextStyle(color: Colors.white70),
          ),
        ],
      ),
    );
  }
}

// POST CARD
class PostCard extends StatelessWidget {
  final String name;
  final String text;
  final IconData icon;

  const PostCard({
    super.key,
    required this.name,
    required this.text,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(
                  backgroundColor: blue,
                  child: Icon(
                    Icons.person,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(text),
            const SizedBox(height: 14),
            Container(
              height: 120,
              width: double.infinity,
              decoration: BoxDecoration(
                color: blue.withOpacity(0.08),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, size: 50, color: blue),
            ),
            Wrap(
              spacing: 4,
              children: [
                TextButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.favorite_border),
                  label: const Text('Like'),
                ),
                TextButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.comment_outlined),
                  label: const Text('Comment'),
                ),
                TextButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.share),
                  label: const Text('Share'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// VIDEOS PAGE
class VideosPage extends StatelessWidget {
  const VideosPage({super.key});

  @override
  Widget build(BuildContext context) {
    const videos = [
      'Sabon salo daga Kano ✨',
      'Learn something new every day 📚',
      'Arewa vibes 🌍',
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Heading(
          icon: Icons.play_circle_fill,
          title: 'Short Videos',
          subtitle: 'Gajerun bidiyo daga al’ummarmu',
        ),
        for (final video in videos)
          Card(
            child: Container(
              height: 170,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [navy, blue],
                ),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.play_circle_fill,
                      color: Colors.white,
                      size: 55,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      video,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Text(
                      'Demo video',
                      style: TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

// MESSAGES PAGE
class MessagesPage extends StatelessWidget {
  const MessagesPage({super.key});

  @override
  Widget build(BuildContext context) {
    const people = [
      'Aisha Musa',
      'Family Group',
      'Usman Bello',
      'Farida Sani',
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Heading(
          icon: Icons.chat,
          title: 'Messages',
          subtitle: 'Saƙonni a wuri guda',
        ),
        for (final person in people)
          Card(
            child: ListTile(
              leading: const CircleAvatar(
                child: Icon(Icons.person),
              ),
              title: Text(person),
              subtitle: const Text(
                'Barka da zuwa DUNIYA CONNECT',
              ),
              trailing: const Icon(
                Icons.arrow_forward_ios,
                size: 16,
              ),
              onTap: () =>
                  ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Real-time chat zai zo nan gaba.',
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

// GROUPS PAGE
class GroupsPage extends StatelessWidget {
  const GroupsPage({super.key});

  @override
  Widget build(BuildContext context) {
    const groups = [
      'Hausa Culture',
      'Technology & Innovation',
      'Business & Marketing',
      'Travel & Adventure',
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Heading(
          icon: Icons.groups,
          title: 'Groups',
          subtitle: 'Haɗu da mutane masu ra’ayi iri ɗaya',
        ),
        for (final group in groups)
          Card(
            child: ListTile(
              leading: const CircleAvatar(
                child: Icon(Icons.groups),
              ),
              title: Text(group),
              subtitle: const Text(
                'Al’ummar DUNIYA CONNECT',
              ),
              trailing: OutlinedButton(
                onPressed: () {},
                child: const Text('Join'),
              ),
            ),
          ),
      ],
    );
  }
}

// WALLET PAGE - DEMO ONLY
class WalletPage extends StatelessWidget {
  const WalletPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: const [
        Heading(
          icon: Icons.account_balance_wallet,
          title: 'DUNIYA Wallet',
          subtitle: 'Wallet da ayyukan kuɗi',
        ),
        _WalletBalance(),
        SizedBox(height: 16),
        WalletAction(
          icon: Icons.send,
          title: 'Transfer Money',
        ),
        WalletAction(
          icon: Icons.phone_android,
          title: 'Buy Airtime',
        ),
        WalletAction(
          icon: Icons.wifi,
          title: 'Buy Data',
        ),
        WalletAction(
          icon: Icons.currency_exchange,
          title: 'Currency Exchange',
        ),
        WalletAction(
          icon: Icons.receipt_long,
          title: 'Transaction History',
        ),
      ],
    );
  }
}

class _WalletBalance extends StatelessWidget {
  const _WalletBalance();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: navy,
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Wallet Balance',
            style: TextStyle(color: Colors.white70),
          ),
          SizedBox(height: 10),
          Text(
            '₦0.00',
            style: TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Demo balance - ba a haɗa biyan kuɗi ba',
            style: TextStyle(color: Colors.white70),
          ),
        ],
      ),
    );
  }
}

class WalletAction extends StatelessWidget {
  final IconData icon;
  final String title;

  const WalletAction({
    super.key,
    required this.icon,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: blue),
        title: Text(title),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 16,
        ),
        onTap: () =>
            ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Wannan sabis yana buƙatar haɗa backend.',
            ),
          ),
        ),
      ),
    );
  }
}

// MARKET PAGE
class MarketPage extends StatelessWidget {
  const MarketPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: const [
        Heading(
          icon: Icons.storefront,
          title: 'DUNIYA Market',
          subtitle: 'Kasuwanci da saye da sayarwa',
        ),
        MarketItem(
          icon: Icons.phone_android,
          name: 'Mobile Phones',
          description: 'Wayoyi da kayan haɗinsu',
        ),
        MarketItem(
          icon: Icons.checkroom,
          name: 'Fashion',
          description: 'Tufafi da kayan sawa',
        ),
        MarketItem(
          icon: Icons.computer,
          name: 'Computers',
          description: 'Kwamfutoci da kayan aiki',
        ),
        MarketItem(
          icon: Icons.home,
          name: 'Home Products',
          description: 'Kayayyakin gida',
        ),
      ],
    );
  }
}

class MarketItem extends StatelessWidget {
  final IconData icon;
  final String name;
  final String description;

  const MarketItem({
    super.key,
    required this.icon,
    required this.name,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: blue.withOpacity(0.1),
          child: Icon(icon, color: blue),
        ),
        title: Text(name),
        subtitle: Text(description),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 16,
        ),
        onTap: () {},
      ),
    );
  }
}

// SERVICES PAGE
class ServicesPage extends StatelessWidget {
  const ServicesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final services = [
      ('NECO / WAEC', Icons.school),
      ('Electricity Bill', Icons.bolt),
      ('TV Subscription', Icons.tv),
      ('Data Transfer', Icons.wifi),
      ('Airtime', Icons.phone_android),
      ('Currency Exchange', Icons.currency_exchange),
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Heading(
          icon: Icons.apps,
          title: 'DUNIYA Services',
          subtitle: 'Ayyuka daban-daban a wuri guda',
        ),
        for (final service in services)
          Card(
            child: ListTile(
              leading: Icon(service.$2, color: blue),
              title: Text(service.$1),
              trailing: const Icon(
                Icons.arrow_forward_ios,
                size: 16,
              ),
              onTap: () =>
                  ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Za a haɗa wannan sabis daga baya.',
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

// PROFILE PAGE
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: navy,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            children: [
              const CircleAvatar(
                radius: 42,
                backgroundColor: Colors.white,
                child: Icon(
                  Icons.person,
                  size: 50,
                  color: blue,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                user?.displayName ?? 'DUNIYA User',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                user?.email ?? '',
                style: const TextStyle(
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const Card(
          child: ListTile(
            leading: Icon(Icons.lock),
            title: Text('Privacy & Security'),
            subtitle: Text('Account security settings'),
          ),
        ),
        const Card(
          child: ListTile(
            leading: Icon(Icons.language),
            title: Text('Language'),
            subtitle: Text(
              'Hausa • English • More languages planned',
            ),
          ),
        ),
      ],
    );
  }
}

// REUSABLE PAGE HEADING
class Heading extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const Heading({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: blue.withOpacity(0.12),
            child: Icon(icon, color: blue),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
