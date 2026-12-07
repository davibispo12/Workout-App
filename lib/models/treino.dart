import 'package:app_academia/models/exercicio.dart';

class Treino {
 final String id;
 final String nome;
 final DateTime data;
 final List <Exercicio> exercicios;
 Treino({required this.id, required this.nome, required this.data, required this.exercicios});

 factory Treino.fromJson(Map<String, dynamic> json){
 return Treino(
  id: json["id"],
  nome: json["nome"],
  data: json ["data"] == null
  ? DateTime.now()
  : DateTime.parse(json['data']),
  exercicios: (json['exercicio'] as List).map((caixa)=>Exercicio.fromJson(Map<String, dynamic>.from(caixa))).toList()
 );
 }

 Map<String, dynamic> toJson (){
 return{
  'id': id,
  'nome': nome,
  'data': data.toIso8601String(),
  'exercicio': exercicios.map((exercicio) => exercicio.toJson()).toList(),
 };
 }

Treino copyWith ({String? id, String? nome, DateTime? data, List <Exercicio>? exercicios}){
 return Treino(
  id: id ?? this.id,
  nome: nome ?? this.nome,
  data: data ?? this.data,
  exercicios: exercicios ?? this.exercicios,
  
  

  );

}

}