/**
 * @Author: Daniel Fehnle
 * @Descrição: Classe responsável pelas ações de confirmação de reserva
 *            (US 2392213 - Omnibees - Tela de resgate de diárias - Confirmar reserva)
 * @Data: 12/08/2022
 */

 public without sharing class ConfirmarReservaController 
 {
     @AuraEnabled
     public static String validacaoReserva(EntradaDTO entrada, Boolean isCommunity, Date dataDeCheckIn)
     {
 
 
         AssetRepository ativoRepository = new AssetRepository();
         CaseRepository casoRepository = new CaseRepository();
         Case caso = casoRepository.obterPorId(entrada.idDoCaso);
         Account conta = caso.Account;
         
 
         System.debug('KAISER-validacaoReserva-ENTRADA:'+JSON.SerializePretty(entrada));
         
         try
         {
 
 
             MarcarReservaOmnibeesUseCase.Input entradaUseCase = converterEntrada(entrada);
 
             //1a Validacao (DIARIASINDISPONIVEIS) = Verificar se o cliente possui ativos com Status "Disponível" 
             //(relacionados às assinaturas selecionadas em tela) e em quantidades iguais às selecionadas pelo usuário
             
             Map<Id, Integer> mapAssinaturasDiarias = new Map<Id, Integer>();
             Boolean diariaIndisponivel = false;
             for(AssinaturaDTO assinatura: entrada.assinaturasAtivas)
             {
                 if(assinatura.diariasSelecionadas > 0)
                 {
                     mapAssinaturasDiarias.put(assinatura.idDaAssinatura, assinatura.diariasSelecionadas);
                 }
             }
             
             Set<Id> setIdAssSelecionadas = new Set<Id>();
             for(AggregateResult ativos: ativoRepository.obterDisponiveisPorAssinaturaGroupBy(mapAssinaturasDiarias.keySet(), dataDeCheckIn))
             {
 
                 Integer totalDiariasAtivos = (Integer) ativos.get('totalDiarias');
                 Id idAssinatura = (Id) ativos.get('SBQQ__CurrentSubscription__c');
                 Integer totalDiariasAssinatura = mapAssinaturasDiarias.get(idAssinatura);
                 setIdAssSelecionadas.add(idAssinatura);
             
                 system.debug('totalDiariasAssinatura: '+totalDiariasAssinatura);
                 system.debug('totalDiariasAtivos: '+totalDiariasAtivos);
             
                 if(totalDiariasAssinatura > totalDiariasAtivos){
                     diariaIndisponivel = true;
                     break;
                 }
             }
 
             for(AssinaturaDTO assinatura: entrada.assinaturasAtivas)
             {
                 if(assinatura.diariasSelecionadas > 0 && !setIdAssSelecionadas.contains(assinatura.idDaAssinatura))
                 {
                     diariaIndisponivel = true;
                     break;
                 }
             }            
 
             if(diariaIndisponivel)
             {
                 ConfirmarReservaController.reservaEmProcessamento(caso.Id,isCommunity, false);
                 ConfirmarReservaController.excluirProtocoloECaso(caso,isCommunity);                    
                 return 'DIARIASINDISPONIVEIS';
             }
 
             //2a Validação = Realizar consulta adimplência do cliente
             try 
             {
                 ControleAdimplenciaVindiUseCase consultaAdimplencia = new ControleAdimplenciaVindiUseCase();
                 Boolean naoTemCobrancas = consultaAdimplencia.consultar(conta.Id_Vindi__c);
                 if(!naoTemCobrancas)
                 {
                     ConfirmarReservaController.reservaEmProcessamento(caso.Id,isCommunity, false);
                     ConfirmarReservaController.excluirProtocoloECaso(caso,isCommunity);                    
                     return 'CLIENTEINADIMPLENTE';
                 }
             }catch(Exception e)
             {
                 if(!Test.isRunningTest())
                 {
                     new Log().excecao(e);
                     throw new ConfirmarReservaControllerException('OUTROSERROS');
                 }
             }
             //Validação = Verificar disponibilidade de quartos - QUARTOINDISPONIVEL
             try 
             {
                 MarcarReservaOmnibeesUseCase marcarReservaOmnibeesUseCase = new MarcarReservaOmnibeesUseCase();
 
                 marcarReservaOmnibeesUseCase.definirHospedeFactory(new HospedeFactory());
                 marcarReservaOmnibeesUseCase.definirResgateFactory(new ResgateFactory());
                 marcarReservaOmnibeesUseCase.definirCasoRepository(casoRepository);
                 MarcarReservaOmnibeesUseCase.definirAtivoRepository(ativoRepository);
                 marcarReservaOmnibeesUseCase.definirUsuarioRepository(new UserRepository());
                 marcarReservaOmnibeesUseCase.definirResgateRepository(new ResgateRepository());
                 marcarReservaOmnibeesUseCase.definirHospedeRepository(new HospedeRepository());
                 marcarReservaOmnibeesUseCase.definirAdministracaoHotelariaRepository(new AdministracaoHotelariaRepository());
                 marcarReservaOmnibeesUseCase.definirMarcarReservaOmnibeesFacade(new MarcarReservaOmnibeesFacade(
                     new MarcarReservaOmnibeesCallout(),
                     new DisponibilidadeHoteisOmnibeesCallout()
                 ));
 
                 marcarReservaOmnibeesUseCase.definirHorarioDeCheckIn(entrada.horarioDeCheckIn);
                 marcarReservaOmnibeesUseCase.definirHorarioDeCheckOut(entrada.horarioDeCheckOut);
                 marcarReservaOmnibeesUseCase.definirDataDeCheckIn(Date.parse(entrada.dataDeCheckIn));
                 marcarReservaOmnibeesUseCase.definirDataDeCheckOut(Date.parse(entrada.dataDeCheckOut));
                 marcarReservaOmnibeesUseCase.definirHorarioDeCheckIn(entrada.horarioDeCheckIn);
                 marcarReservaOmnibeesUseCase.definirPontuacao(entrada.pontuacao);
 
                 System.debug('kaiser----------------- validacaoReserva ---------------- ');
                 System.debug('kaiser-dataDeCheckIn: '+ Date.parse(entrada.dataDeCheckIn));
                 System.debug('kaiser-dataDeCheckOut: '+ Date.parse(entrada.dataDeCheckOut));
 
                 system.debug('KAISER-entradaUseCase: '+ JSON.SerializePretty(entradaUseCase));
                 
                 MarcarReservaOmnibeesUseCase.executar(entradaUseCase);
             }catch(Exception e)
             {
                 String msgErro = e.getMessage();
                 if(msgErro.startsWith('O quarto') && msgErro.contains('não está disponível'))
                 {
                     ConfirmarReservaController.reservaEmProcessamento(caso.Id,isCommunity, false);
                     ConfirmarReservaController.excluirProtocoloECaso(caso,isCommunity);
                     return 'QUARTOINDISPONIVEL';
                 }
                 new Log().excecao(e);
                 throw new ConfirmarReservaControllerException('OUTROSERROS');
             }    
         }catch(Exception e)
         {
             ConfirmarReservaController.reservaEmProcessamento(caso.Id,isCommunity, false);
             ConfirmarReservaController.excluirProtocoloECaso(caso,isCommunity);
             if(e.getMessage() != 'OUTROSERROS'){ new Log().excecao(e); }
             return 'OUTROSERROS';
         }
         
         return 'SUCESSO';
     }
 
    @AuraEnabled
    public static Resgate__c obterPorIdCasoAndCheckinAndCheckout(EntradaDTO entrada)
    {
        return new ResgateRepository().obterPorIdCasoAndCheckinAndCheckout(entrada.idDoCaso, Date.parse(entrada.dataDeCheckIn), Date.parse(entrada.dataDeCheckOut));

    }

     //DEFECT 2417445 - Marcação Duplicada - Daniel Fehnle 22/08/2022
     @AuraEnabled
     public static String reservaEmProcessamento(Id idDoCaso, Boolean isCommunity, Boolean isRunning)
     {
         AccountRepository contaRepo = new AccountRepository();
         Case caso = new CaseRepository().obterPorId(idDoCaso);
 
         try 
         {
             Account conta = caso.Account;
             if(conta.Marcacao_De_Reserva_Em_Processamento__c && isRunning)
             {
                 return 'RESERVAEMPROCESSAMENTO';
             }else
             {
                 conta.Marcacao_De_Reserva_Em_Processamento__c = isRunning;
                 contaRepo.atualizar(conta);
             }
         }catch(Exception e)
         {
             new Log().excecao(e);
             ConfirmarReservaController.excluirProtocoloECaso(caso,isCommunity);
             return 'OUTROSERROS';
         }
         return 'SUCESSO';
     }
     //Fim DEFECT 2417445 - Marcação Duplicada - Daniel Fehnle 22/08/2022
 
     @AuraEnabled
     public static Id criarProtocoloECaso()
     {
         ProtocoloRepository protoRepo = new ProtocoloRepository();
         CaseRepository caseRepo = new CaseRepository();
         ContactRepository contatoRepo = new ContactRepository();
         AdministracaodeAssuntosRepository assuntoRepo = new AdministracaodeAssuntosRepository();
 
         Account conta = new UserRepository().obterUsuarioComConta(UserInfo.getUserId()).Account;
         system.debug('conta porta: '+conta);
         Contact contato = new ContactRepository().obterContatoPrincipalDa(conta);
 
         //1. Criar registro de Protocolo
         Protocolo__c protocolo = new Protocolo__c();
         protocolo.Conta__c = conta.Id;
         protocolo.Contato__c = contato.Id;
         protocolo.Origem__c = 'Portal do Cliente';
         protoRepo.cadastrar(protocolo);
 
         //2. Criar registro de Caso
         Administracao_de_Assuntos__c assunto = assuntoRepo.obterPorIdExterno(IdExternoDeAdministracaodeAssuntos.MARCACAO_DE_RESERVA);
         Case caso = new Case();
         caso.Protocolo__c = protocolo.Id;
         caso.AccountId = conta.Id;
         caso.ContactId = contato.Id;
         caso.Assunto__c = assunto?.Id; //Marcação de reserva.
         caso.Origin = 'Portal do Cliente';
         caso.Status = CasePickListsValues.NOVO;
         caso.Categoria__c = 'Solicitação';
         caseRepo.cadastrar(caso);
 
         return caso.Id;
     }
 
     private static void excluirProtocoloECaso(Case caso, Boolean isCommunity)
     {
         if(isCommunity && caso.Id != null)
         {
             ProtocoloRepository protoRepo = new ProtocoloRepository();
             CaseRepository caseRepo = new CaseRepository();
     
             Protocolo__c protocolo = new Protocolo__c(Id = caso.Protocolo__c);
     
             caseRepo.excluir(caso);
             protoRepo.excluir(protocolo);
         }
     }
 
     private static CriancaOmnibees converterCrianca(CriancaDTO criancaDTO) 
     {
         CriancaOmnibees crianca = new CriancaOmnibees();
 
         crianca.definirIdade(criancaDTO.idade);
 
         return crianca;
     }
 
     private static List<CriancaOmnibees> converterCriancas(List<CriancaDTO> criancasDTOs) 
     {
         List<CriancaOmnibees> criancas = new List<CriancaOmnibees>();
 
         for(CriancaDTO criancaDTO : criancasDTOs)
         {
             criancas.add(converterCrianca(criancaDTO));
         }
 
         return criancas;
     }
 
     private static HospedesOmnibees converterHospedesDoQuarto(HospedesDTO hospedesDoQuartoDTO) 
     {
         HospedesOmnibees hospedesDoQuarto = new HospedesOmnibees();
 
         hospedesDoQuarto.definirAdultos(hospedesDoQuartoDTO.adultos);
         hospedesDoQuarto.definirCriancas(converterCriancas(hospedesDoQuartoDTO.criancas));
 
         return hospedesDoQuarto;
     }
 
     private static List<HospedesOmnibees> converterHospedesDosQuartos(List<HospedesDTO> hospedesDosQuartosDTOs)
     {
         List<HospedesOmnibees> hospedesDosQuartos = new List<HospedesOmnibees>();
 
         for(HospedesDTO hospedesDoQuartoDTO : hospedesDosQuartosDTOs)
         {
             hospedesDosQuartos.add(converterHospedesDoQuarto(hospedesDoQuartoDTO));
         }
 
         return hospedesDosQuartos;
     }
 
     private static List<QuartoTarifadoOmnibees> converterQuartosEscolhidos(QuartosEscolhidosDTO quartoEscolhidoDTO)
     {
         List<QuartoTarifadoOmnibees> quartosTarifados = new List<QuartoTarifadoOmnibees>();
 
         for(Integer indice = 0; indice < quartoEscolhidoDTO.quantidade; indice++)
         {
             QuartoTarifadoOmnibees quartoTarifado = new QuartoTarifadoOmnibees();
 
             quartoTarifado.definirIdDaTarifa(quartoEscolhidoDTO.idDaTarifa);
             quartoTarifado.definirIdDoQuarto(quartoEscolhidoDTO.idDoQuarto);
             quartoTarifado.definirPolitica(quartoEscolhidoDTO.politica);
             quartoTarifado.definirRegimeAlimentacao(quartoEscolhidoDTO.regimeAlimentacao);
             quartoTarifado.definirQuantidadeDeQuartos(quartoEscolhidoDTO.quantidade);
             quartoTarifado.definirRoomStayCandidateRPH(quartoEscolhidoDTO.roomStayCandidateRPH);
             quartoTarifado.definirQuantidadeDeAdultos(quartoEscolhidoDTO.qtdAdultos);
             quartoTarifado.definirQuantidadeDeCriancas(quartoEscolhidoDTO.qtdCriancas);
     
             quartosTarifados.add(quartoTarifado);
         }
 
         return quartosTarifados;
     }
 
     private static List<QuartoTarifadoOmnibees> converterQuartosTarifados(List<QuartosEscolhidosDTO> quartosEscolhidosDTOs)
     {
         List<QuartoTarifadoOmnibees> quartosTarifados = new List<QuartoTarifadoOmnibees>();
 
         for(QuartosEscolhidosDTO quartosEscolhidosDTO : quartosEscolhidosDTOs){
             quartosTarifados.addAll(converterQuartosEscolhidos(quartosEscolhidosDTO));
         }
 
         return quartosTarifados;
     }
 
     private static Map<Id,SubscriptionOmnibees> converterAssinaturasAtivas(List<AssinaturaDTO> assinaturaDTO)
     {
         Map<Id,SubscriptionOmnibees> mapAssinaturasAtivas = new Map<Id,SubscriptionOmnibees>();
 
         for(AssinaturaDTO assinaturaAtivaDTO : assinaturaDTO)
         {
             SubscriptionOmnibees assinatura = new SubscriptionOmnibees();
             assinatura.idDaAssinatura       = assinaturaAtivaDTO.idDaAssinatura;
             assinatura.nomeAssinatura       = assinaturaAtivaDTO.nomeAssinatura;
             assinatura.diariasSelecionadas  = assinaturaAtivaDTO.diariasSelecionadas;
             assinatura.diariasDisponiveis   = assinaturaAtivaDTO.diariasDisponiveis;
 
             if(assinatura.diariasSelecionadas > 0)
             {
                 mapAssinaturasAtivas.put(assinatura.idDaAssinatura, assinatura);
             }
         }
 
         return mapAssinaturasAtivas;
     }    
 
     private static MarcarReservaOmnibeesUseCase.Input converterEntrada(EntradaDTO entradaController)
     {
         MarcarReservaOmnibeesUseCase.Input entradaUseCase = new MarcarReservaOmnibeesUseCase.Input();
 
         entradaUseCase.definirIdDoCaso(entradaController.idDoCaso);
         entradaUseCase.definirDataDeCheckIn(Date.parse(entradaController.dataDeCheckIn));
         entradaUseCase.definirDataDeCheckOut(Date.parse(entradaController.dataDeCheckOut));
         entradaUseCase.definirCodigoDoHotel(entradaController.codigoDoHotel);
         entradaUseCase.definirHospedesDosQuartos(converterHospedesDosQuartos(entradaController.hospedesDosQuartos));
         entradaUseCase.definirQuartosTarifados(converterQuartosTarifados(entradaController.quartosEscolhidos));	//DEFEITO 2431555 - Kaiser - 30/08/2022
         entradaUseCase.definirMapaAssinaturasAtivas(converterAssinaturasAtivas(entradaController.assinaturasAtivas));
 
         System.debug('kaiser----------------- converterEntrada ---------------- ');
         System.debug('kaiser-entradaController: '+ entradaController);
         System.debug('kaiser-dataDeCheckIn: '+ Date.parse(entradaController.dataDeCheckIn));
         System.debug('kaiser-dataDeCheckOut: '+ Date.parse(entradaController.dataDeCheckOut));  
         System.debug('kaiser-entradaUseCase.obterDataDeCheckIn(): '+ entradaUseCase.obterDataDeCheckIn());
         System.debug('kaiser-entradaUseCase.obterDataDeCheckOut(): '+ entradaUseCase.obterDataDeCheckOut());
 
         return entradaUseCase;
     }   
 
     public class EntradaDTO 
     {
         @AuraEnabled public Id idDoCaso {get; set;}
         @AuraEnabled public Integer codigoDoHotel {get; set;}
         @AuraEnabled public String dataDeCheckIn {get; set;}
         @AuraEnabled public String dataDeCheckOut {get; set;}
         @AuraEnabled public String horarioDeCheckIn {get; set;}
         @AuraEnabled public String horarioDeCheckOut {get; set;}    
         @AuraEnabled public Integer pontuacao {get; set;}
         @AuraEnabled public Integer quantidadeDeDiarias {get; set;}
         @AuraEnabled public List<HospedesDTO> hospedesDosQuartos {get; set;}
         @AuraEnabled public List<QuartosEscolhidosDTO> quartosEscolhidos {get; set;}
         @AuraEnabled public List<AssinaturaDTO> assinaturasAtivas {get; set;}
     }
 
     public class AssinaturaDTO {
         @AuraEnabled public String idDaAssinatura {get; set;}
         @AuraEnabled public String nomeAssinatura {get; set;}
         @AuraEnabled public Integer diariasDisponiveis {get; set;}
         @AuraEnabled public Integer diariasSelecionadas {get; set;}
     }  
     
     public class HospedesDTO 
     {
         @AuraEnabled public Integer adultos {get; set;}
         @AuraEnabled public List<CriancaDTO> criancas {get; set;}
     }
 
     public class CriancaDTO 
     {
         @AuraEnabled public Integer idade {get; set;}
     }
 
     public class QuartosEscolhidosDTO
     {
         @AuraEnabled public Integer idDoQuarto           {get; set;}
         @AuraEnabled public Integer idDaTarifa           {get; set;}
         @AuraEnabled public Integer quantidade           {get; set;}
         @AuraEnabled public String  politica             {get; set;}
         @AuraEnabled public String  regimeAlimentacao    {get; set;}
         @AuraEnabled public Integer roomStayCandidateRPH {get; set;}
         @AuraEnabled public Integer qtdAdultos           {get; set;}
         @AuraEnabled public Integer qtdCriancas          {get; set;}
     }
 
     public class ConfirmarReservaControllerException extends Exception {}    
 }	