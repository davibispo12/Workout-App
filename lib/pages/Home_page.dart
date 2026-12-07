import 'package:app_academia/controllers/AuthController.dart';
import 'package:app_academia/controllers/ThemeController.dart';
import 'package:app_academia/controllers/TreinoController.dart';
import 'package:app_academia/models/treino.dart';
import 'package:app_academia/pages/Treino_novo.dart';
import 'package:app_academia/pages/Visualizar_exercicios.dart';
import 'package:flutter/material.dart';
 import 'package:fl_chart/fl_chart.dart';

class Home_page extends StatefulWidget {
  const Home_page({super.key});

  @override
  State<Home_page> createState() => _Home_pageState();
}

class _Home_pageState extends State<Home_page> {
    String? exercicioEscolhido;

     @override
    void initState() {
    super.initState();
    Treinocontroller().carregar();
  }
    
  @override
  Widget build(BuildContext context) {
 
    return DefaultTabController(
      length: 3, 
      child: Scaffold( 
      appBar: AppBar(
        title: Text("App Academia"),
        actions: [
          IconButton(
            onPressed: (){
              Authcontroller().sair();
            },
             icon: Icon(Icons.logout)
             ),
          IconButton(
            onPressed: (){
             final temaNovo = Themecontroller().themenotifier.value == ThemeMode.dark
             ? ThemeMode.light
             : ThemeMode.dark;
             Themecontroller().trocar(temaNovo);
            }, 
            icon: Icon(Icons.brightness_6)
            )
        ],
        bottom: TabBar(
          tabs: [
            Tab(text: 'Treino',),
            Tab(text: 'Historico',),
            Tab(text: 'Progresso'),
          ]
          ),
      ),

       body: 
      TabBarView(
        children: [
          ValueListenableBuilder<List<Treino>>(
          valueListenable: Treinocontroller().notifier, 
          builder: (context, listaDeTreinos, child){
            final resultadoOrganizar = Treinocontroller().organizar(listaDeTreinos);
            return ListView.builder(
              itemCount: resultadoOrganizar.length,
              itemBuilder: (context, index) {
                final treino = resultadoOrganizar[index];
                return ListTile(
                  title: Text(treino.nome),
                  subtitle: Text('${treino.data.day}/${treino.data.month}/${treino.data.year}'),
                  trailing: Row(
                     mainAxisSize: MainAxisSize.min,
                  children: [
                    ElevatedButton(
                      onPressed: (){
                        Navigator.push(
                        context, 
                        MaterialPageRoute(builder: (context)=>VisualizarExercicios(treino: treino))
                        );
                      }, 
                      child: Text("Vizualizar exercícios")
                      ),
                   ElevatedButton(
                     onPressed: (){Navigator.push(
                       context,
                       MaterialPageRoute(builder: (context)=> TreinoNovo(treinoParaEditar: treino,))
                       );},
                      child: Text('Editar')
                      ),
          
                   ElevatedButton(
                    onPressed: (){Treinocontroller().remove(treino.id);}, 
                    child: Text("Excluir")
                    ),

                    IconButton(
                      onPressed: (){Treinocontroller().repetir(treino);}, 
                      icon: Icon(Icons.replay)
                      )
                    ]
                    )
                    
                );
              },
            );
          }
          ),
          ValueListenableBuilder <List<Treino>>(
            valueListenable: Treinocontroller().notifier, 
            builder: (context, listaDeTreinos, child){
            final resultadodoOrdenado = Treinocontroller().ordenarPorData(listaDeTreinos);
            return ListView.builder(
              itemCount: resultadodoOrdenado.length,
              itemBuilder: (context, index) {
                final treino = resultadodoOrdenado[index];
                return ListTile(
                  title: Text(treino.nome),
                  subtitle: Text('${treino.data.day}/${treino.data.month}/${treino.data.year}'),

                  trailing: ElevatedButton(
                    onPressed: (){
                        Navigator.push(
                        context, 
                        MaterialPageRoute(builder: (context)=>VisualizarExercicios(treino: treino))
                        );
                    }, 
                    child: Text("Vizualizar exercícios")
                    ),
                    
                );
              },
            );
          }
            ),

         ValueListenableBuilder<List<Treino>>(
            valueListenable: Treinocontroller().notifier, 
            builder:(context, listaDeTreinos, child){
              final opcoesExercicios = Treinocontroller().nomeDosExercicios(listaDeTreinos);
              
              final escolhaValida = opcoesExercicios.contains(exercicioEscolhido)
                    ? exercicioEscolhido
                    : null;

              Widget avisoCarregarProgresso;
              if (escolhaValida == null){
              avisoCarregarProgresso = Text("Escolha um Exercicio");
              } else{
                final pontos = Treinocontroller().pontoDosExercicios(listaDeTreinos, escolhaValida);
                if (pontos.length <= 1){
                avisoCarregarProgresso = Text("Precisa conter mais de um treino para mostrar a evolução");
                }
                else {
                  List<FlSpot> coordenadas = [];
                  for (int i = 0; i < pontos.length; i++){
                    coordenadas.add(FlSpot(i.toDouble(), pontos[i].carga));
                  }
                  avisoCarregarProgresso = Padding(
                    padding: const EdgeInsets.all(24),
                    child: SizedBox(
                      height: 300,
                      child: LineChart(
                        LineChartData(
                          lineBarsData: [
                            LineChartBarData(spots: coordenadas)
                          ],
                          titlesData: FlTitlesData(
                            topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                interval: 1,
                                getTitlesWidget: (value, meta) {
                                  final posicao = value.toInt();
                                  final ponto = pontos[posicao];
                                  return Text('${ponto.data.day}/${ponto.data.month}');
                                },  
                                
                    
                    
                              )
                            )
                    
                    
                    
                          )
                        )
                      ),
                    ),
                  );
                }
              }

              return Column(
                children: [
                  DropdownButton<String>(
                    hint: Text('Escolha um Exercício'),
                    value : escolhaValida,
                    items: opcoesExercicios.map((exercicio){
                      return DropdownMenuItem(
                        value: exercicio,
                        child: Text(exercicio)
                        
                        );
                    }).toList(), 
                    
                    
                    onChanged: (novoExercicio){
                      setState(() {
                        exercicioEscolhido = novoExercicio;
                      });
                    }
                    
                    ),
                    avisoCarregarProgresso
                ],
              );

            }
            )
        ],
      ),
      floatingActionButton: 
       FloatingActionButton(
        onPressed: (){
          Navigator.push(
            context, 
            MaterialPageRoute(builder: (context) => TreinoNovo(),)
            );
            },
        child: Icon(Icons.add)
        
        ),
      ));
  }
}