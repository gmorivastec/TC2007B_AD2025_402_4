// 1 - instala firebase cli 
// https://firebase.google.com/docs/cli
// sigue instrucciones para tu OS

// 2 - firebase login

// 3 - instala flutterfire
// dart pub global activate flutterfire_cli
// si no reconoce el comando "dart" agrega la ubicación de tu flutter/bin a PATH

// 4 - instala librería 
// flutter pub add firebase_core

// 5 - instala paquete de auth
// flutter pub add firebase_auth

// 6 - instala paquete de firestore
// flutter pub add cloud_firestore

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_firebase/firebase_options.dart';

Future<void> main() async{

  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform
  );

  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: Scaffold(
        body: Center(
          child: RealTimeWidget(),
        ),
      ),
    );
  }
}

class LoginWidget extends StatefulWidget {
  const LoginWidget({super.key});

  @override
  State<LoginWidget> createState() => _LoginWidgetState();
}

class _LoginWidgetState extends State<LoginWidget> {

  // vamos a agregar un par de controladores
  // son objetos asociados a un widget de entrada y sirven para mantenerse alerta
  // de sus cambios de estado

  TextEditingController login = TextEditingController();
  TextEditingController password = TextEditingController();

  @override
  void setState(VoidCallback fn) {
    super.setState(fn);

    login.text = "";
    password.text = "";
  }

  @override
  Widget build(BuildContext context) {

    // suscribir a updates en tiempo real de autenticación
    // usando el patrón de diseño - singleton
    // https://en.wikipedia.org/wiki/Singleton_pattern
    FirebaseAuth.instance.authStateChanges().listen(
      (User? user) {
        // objetos declarados con una clase seguida de "?" son nulleables
        if(user != null) {
          print("* USUARIO VÁLIDO: ${user.uid}");
        } else {
          print("*** SIGNED OUT-EADO");
        }
      }
    );

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(10.0),
          child: TextField(
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              labelText: 'Login'
            ),
            controller: login
          )
        ),
        Container(
          padding: const EdgeInsets.all(10.0),
          child: TextField(
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              labelText: 'Password'
            ),
            controller: password,
            obscureText: true,
          ),
        ),
        TextButton(
          child: const Text("Registrarse"),
          onPressed: () async {
            try {
              final user = 
              await FirebaseAuth.instance.createUserWithEmailAndPassword(
                email: login.text, 
                password: password.text
              );
              print("REGISTRADO: ${user.user?.uid}");
            } catch(e) {
              print(e);
            } finally {
              // recuerda que este código siempre se ejecuta
              // es útil para limpieza / liberación de recursos
            }
          }
        ),
        TextButton(
          child: const Text("Log in"),
          onPressed: () async {
            try{
              final user = await FirebaseAuth.instance.signInWithEmailAndPassword(
                email: login.text, 
                password: password.text
              );

              print("LOGGEADO: ${user.user?.uid}");
            } catch(e) {
              print(e);
            }
          }
        ),
        TextButton(
          child: const Text("Log out"),
          onPressed: () async {
            await FirebaseAuth.instance.signOut();
            print("SIGNOUTEADO");
          }
        ),
        TextButton(
          child: const Text("Agregar registro"),
          onPressed: () {

            final puppy = <String, dynamic> {
              "nombre" : "El Milaneso",
              "raza" : "Callejero",
              "edad" : 8
            };

            FirebaseFirestore.instance
            .collection("perritos")
            .add(puppy)
            .then((DocumentReference document) {
              print("nuevo documento creado: ${document.id}");
            });
          }
        ),
        TextButton(
          child: const Text("Query"),
          onPressed: () {
            FirebaseFirestore.instance
            .collection("perritos")
            .get()
            .then((QuerySnapshot perritos) {
              for(var perritoActual in perritos.docs) {
                print("DOCUMENTO ACTUAL: ${perritoActual.data()}");
              }
            });
          }
        ),
      ],
    );
  }
}

class RealTimeWidget extends StatefulWidget {
  const RealTimeWidget({super.key});

  @override
  State<RealTimeWidget> createState() => _RealTimeWidgetState();
}

class _RealTimeWidgetState extends State<RealTimeWidget> {

  final Stream<QuerySnapshot> perritosStream = 
  FirebaseFirestore.instance.collection("perritos").snapshots();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: perritosStream, 
      builder: (BuildContext context, AsyncSnapshot<QuerySnapshot> snapshot) {

        if(snapshot.hasError) {
          return const Text("ERROR EN QUERY");
        }

        if(snapshot.connectionState == ConnectionState.waiting) {
          return const CircularProgressIndicator();
        }

        // si llegamos acá es que tenemos datos que presentar
        return ListView(
          children: snapshot.data!.docs.map(
            (DocumentSnapshot doc) {
              // paso 1 
              // obtener datos para el doc actual
              Map<String, dynamic> data = doc.data()! as Map<String, dynamic>;

              // paso 2 regresar widget
              return ListTile(
                title: Text(data['nombre']),
                subtitle: Text(data['raza'])
              );
            }
          ).toList().cast()
        );
      }
    );
  }
}
