import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'person.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();

  Hive.registerAdapter(PersonAdapter());

  await Hive.openBox<Person>('personBox');

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hive Demo',
      home: PersonPage(),
    );
  }
}

class PersonPage extends StatefulWidget {
  @override
  _PersonPageState createState() => _PersonPageState();
}

class _PersonPageState extends State<PersonPage> {
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();

  final box = Hive.box<Person>('personBox');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Hive Local Storage ')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _nameController,
              decoration: InputDecoration(labelText: 'Name'),
            ),
            TextField(
              controller: _ageController,
              decoration: InputDecoration(labelText: 'Age'),
              keyboardType: TextInputType.number,
            ),
            SizedBox(height: 10),
            ElevatedButton(
              onPressed: () {
                final String name = _nameController.text;
                final int? age = int.tryParse(_ageController.text);
                if (name.isNotEmpty && age != null) {
                  final person = Person(name: name, age: age);
                  box.add(person);
                  _nameController.clear();
                  _ageController.clear();
                  setState(() {});
                }
              },
              child: Text('Add Person'),
            ),
            SizedBox(height: 20),
            Expanded(
              child: ValueListenableBuilder(
                valueListenable: box.listenable(),
                builder: (context, Box<Person> persons, _) {
                  if (persons.isEmpty) {
                    return Center(child: Text('No persons added yet.'));
                  }
                  return ListView.builder(
                    itemCount: persons.length,
                    itemBuilder: (_, index) {
                      final person = persons.getAt(index);
                      return ListTile(
                        title: Text(person?.name ?? ''),
                        subtitle: Text('Age: ${person?.age ?? ''}'),
                        trailing: IconButton(
                          icon: Icon(Icons.delete),
                          onPressed: () {
                            persons.deleteAt(index);
                          },
                        ),
                      );
                    },
                  );
                },
              ),
            )
          ],
        ),
      ),
    );
  }
}
