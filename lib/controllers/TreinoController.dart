import 'package:app_academia/models/exercicio.dart';
import 'package:app_academia/models/ponto_carga.dart';
import 'package:app_academia/models/treino.dart';
import 'package:app_academia/notifier/treino_notifier.dart';
import 'package:app_academia/service_locator/service_locator.dart';
import 'package:app_academia/storage/hivestorageservice.dart';
import 'package:uuid/uuid.dart';

class Treinocontroller {
final TreinoNotifier notifier = getIt<TreinoNotifier>();
final StorageService service = getIt<StorageService>();


Future<void> add (Treino treino) async{
 final listaNova = [...notifier.value,treino];
 await service.salvarTreinos(listaNova);
 notifier.value = listaNova;
}

Future<void> remove (String id) async{
 final listaNova = notifier.value.where((t)=> t.id != id).toList();
 await service.salvarTreinos(listaNova);
 notifier.value = listaNova;
}

Future<void> update (Treino treinoatualizado) async {
 final listaNova = notifier.value.map((t){
    if (t.id == treinoatualizado.id){
       return treinoatualizado;
    }
    return t;
 }).toList();
 await service.salvarTreinos(listaNova);
 notifier.value = listaNova;
}

void reorder (int indiceAntigo, int indiceNovo){
 final listaNova = [...notifier.value];
 final item = listaNova.removeAt(indiceAntigo);
 listaNova.insert(indiceNovo, item);
 notifier.value = listaNova;
}

Future<void> carregar () async {
 final treinoColetado = await service.buscarTreinos();
 notifier.value = treinoColetado;

}

 Future <void> repetir (Treino treino) async {
  final id= Uuid().v4();
  final data = DateTime.now();
  final treinoRepetir = treino.copyWith(id: id, data: data);
  await add(treinoRepetir);
 }

 List <Treino> organizar (List<Treino> treinos){
  Map<String, Treino> gavetas = {};
   
  for (int i =0; i < treinos.length; i++ ){
    final treino = treinos[i];
    final treinoGuardado = gavetas [treino.nome];
    
    if (treinoGuardado == null || treino.data.isAfter(treinoGuardado.data)){
      gavetas[treino.nome] = treino;
    }
  }
  return gavetas.values.toList();
 }

 List <Treino> ordenarPorData (List<Treino> treino) {
  final copia = [...treino];
  copia.sort((a, b) => b.data.compareTo(a.data));
  return copia;
 }

 //Grafico:

 List<String> nomeDosExercicios (List<Treino> treino){
   List <String> exerciciosDoGrafico = [];
   
   for (int i = 0; i < treino.length; i++){
    final treinoDaVez = treino[i];  
    
    for (int j = 0; j < treinoDaVez.exercicios.length; j++){
      final exercicioDaVez = treinoDaVez.exercicios[j];
      final nome = exercicioDaVez.nome.trim().toLowerCase();

    if (!exerciciosDoGrafico.contains(nome)) {
      exerciciosDoGrafico.add(nome);
  } 
    }

     }
     return exerciciosDoGrafico;
 }

 List<ItemDoGrafico> pontoDosExercicios (List <Treino> treino, String exercicioEscolhido) {
   List<ItemDoGrafico> ponto = [];
    
    for (int i =0; i < treino.length; i++){
      final treinoDaVez = treino[i];
      
      for(int j = 0; j < treinoDaVez.exercicios.length; j++){
        final exercicioDaVez = treinoDaVez.exercicios[j];
        final nome = exercicioDaVez.nome.trim().toLowerCase();
  
        if (nome == exercicioEscolhido){
          ponto.add(ItemDoGrafico(
            carga: exercicioDaVez.carga, 
            data: treinoDaVez.data
            ));
        }
      }
    }
   ponto.sort((a, b) => a.data.compareTo(b.data));
   return ponto;
 } 


 }
 

