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

        Log log = new Log();
        DisponibilidadeHoteisOmnibeesCallout obterDispCallout = new DisponibilidadeHoteisOmnibeesCallout(log);
        MarcarReservaOmnibeesCallout marcarReservaCallout = new MarcarReservaOmnibeesCallout(log);
        ProdutoAssinaturaVindiCallout produtoAssinaturaVindiCallOut = new ProdutoAssinaturaVindiCallout(log);
        
        try
        {
            MarcarReservaOmnibeesUseCase.Input entradaUseCase = converterEntrada(entrada);
            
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
                marcarReservaOmnibeesUseCase.definirProductRepository(new ProductRepository());
                marcarReservaOmnibeesUseCase.definirAdministracaoHotelariaRepository(new AdministracaoHotelariaRepository());
                marcarReservaOmnibeesUseCase.definirMarcarReservaOmnibeesFacade(new MarcarReservaOmnibeesFacade(
                    marcarReservaCallout,
                    obterDispCallout
                ));
                marcarReservaOmnibeesUseCase.definirProdutoAssinaturaVindiCallout(produtoAssinaturaVindiCallOut);

                marcarReservaOmnibeesUseCase.definirHorarioDeCheckIn(entrada.horarioDeCheckIn);
                marcarReservaOmnibeesUseCase.definirHorarioDeCheckOut(entrada.horarioDeCheckOut);
                marcarReservaOmnibeesUseCase.definirDataDeCheckIn(Date.valueOf(entrada.dataDeCheckIn.substringBefore('T')));
                marcarReservaOmnibeesUseCase.definirDataDeCheckOut(Date.valueOf(entrada.dataDeCheckOut.substringBefore('T')));
                marcarReservaOmnibeesUseCase.definirHorarioDeCheckIn(entrada.horarioDeCheckIn);
                marcarReservaOmnibeesUseCase.definirQuantidadeParcelasComplemento(entrada.quantidadeParcelasComplemento);
                marcarReservaOmnibeesUseCase.definirValorTotalComplemento(entrada.valorTotalComplemento);
                marcarReservaOmnibeesUseCase.definirDataProximoVencimento(entrada.dataProximoVencimento);
                
                marcarReservaOmnibeesUseCase.executar(entradaUseCase);

                //registrar log com os parametros de entrada
                Log__c logEntrada = new Log__c();
                logEntrada.Tipo__c = LogTipo.PONTUACAO_RESERVA_OMNIBEES;
                logEntrada.Dados_Requisicao__c = JSON.serialize(entrada);
                log.logs.add(logEntrada);
                
                log.setContaId(conta.Id);
                log.salvar();
            } catch(Exception e) {
                throw e;
            }    
        } catch(Exception e) {
            ConfirmarReservaController.reservaEmProcessamento(caso.Id,isCommunity, false);
            ConfirmarReservaController.excluirProtocoloECaso(caso,isCommunity);
            
            String msgErro = e.getMessage();
            String tipoErro = 'OUTROSERROS';

            if (msgErro.startsWith('O quarto') && msgErro.contains('não está disponível')) {
                tipoErro = 'QUARTOINDISPONIVEL';
            }

            log.excecaoSemSalvar(e);
            log.setContaId(conta.Id);
            log.salvar();

            return tipoErro;
        }
        
        return 'SUCESSO';
    }

    @AuraEnabled
    public static Resgate__c obterPorIdCasoAndCheckinAndCheckout(EntradaDTO entrada)
    {
        return new ResgateRepository().obterPorIdCasoAndCheckinAndCheckout(entrada.idDoCaso, Date.valueOf(entrada.dataDeCheckIn.substringBefore('T')), Date.valueOf(entrada.dataDeCheckOut.substringBefore('T')));

    }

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

        Protocolo__c protocolo = new Protocolo__c();
        protocolo.Conta__c = conta.Id;
        protocolo.Contato__c = contato.Id;
        protocolo.Origem__c = 'Portal do Cliente';
        protoRepo.cadastrar(protocolo);

        Administracao_de_Assuntos__c assunto = assuntoRepo.obterPorIdExterno(IdExternoDeAdministracaodeAssuntos.MARCACAO_DE_RESERVA);
        Case caso = new Case();
        caso.Protocolo__c = protocolo.Id;
        caso.AccountId = conta.Id;
        caso.ContactId = contato.Id;
        caso.Assunto__c = assunto?.Id;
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

    private static List<HospedesNomeadosOmnibees> converterHospedesDosQuartos(List<HospedesDTO> hospedesDosQuartosDTOs)
    {
        List<HospedesNomeadosOmnibees> hospedesDosQuartos = new List<HospedesNomeadosOmnibees>();

        for (Integer i = 0; i < hospedesDosQuartosDTOs.size(); i++) {
            HospedesNomeadosOmnibees hospedesNomeados = new HospedesNomeadosOmnibees();
            hospedesNomeados.adultos = new List<AdultoNomeadoOmnibees>();
            hospedesNomeados.criancas = new List<CriancaNomeadaOmnibees>();

            for (Integer j = 0; j < hospedesDosQuartosDTOs[i].hospedes.size(); j++) {
                HospedeDTO hospedeDto = hospedesDosQuartosDTOs[i].hospedes[j];
                if (hospedeDto.Idade == null) {
                    AdultoNomeadoOmnibees adulto = new AdultoNomeadoOmnibees();
                    adulto.definirNome(hospedeDto.Name);
                    adulto.definirPrincipal(i == 0 && j == 0);
                    if(hospedeDto.Cpf != null) {
                        String tempCpf = hospedeDto.Cpf.replace('-', '').replace('/','').replace('.','');
                        adulto.definirCpf(tempCpf.length() == 11 ? tempCpf : null);
                    }
                    if(hospedeDto.DataNascimento != null) adulto.definirDataNascimento(hospedeDto.DataNascimento);
                    if(hospedeDto.TelefoneContato != null) adulto.definirTelefoneContato(hospedeDto.TelefoneContato);

                    hospedesNomeados.adultos.add(adulto);
                } else {
                    CriancaNomeadaOmnibees crianca = new CriancaNomeadaOmnibees();
                    crianca.definirNome(hospedeDto.Name);
                    crianca.definirIdade(hospedeDto.Idade);
                    if(hospedeDto.Cpf != null) {
                        String tempCpf = hospedeDto.Cpf.replace('-', '').replace('/','').replace('.','');
                        crianca.definirCpf(tempCpf.length() == 11 ? tempCpf : null);
                    }
                    if(hospedeDto.DataNascimento != null) crianca.definirDataNascimento(hospedeDto.DataNascimento);
                    if(hospedeDto.TelefoneContato != null) crianca.definirTelefoneContato(hospedeDto.TelefoneContato);

                    hospedesNomeados.criancas.add(crianca);
                }
            }

            hospedesDosQuartos.add(hospedesNomeados);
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
            quartoTarifado.definirExtrasIncluidos(quartoEscolhidoDTO.extrasIncluidos);
            quartoTarifado.definirQuantidadeDeQuartos(quartoEscolhidoDTO.quantidade);
            quartoTarifado.definirRoomStayCandidateRPH(quartoEscolhidoDTO.roomStayCandidateRPH);
            quartoTarifado.definirQuantidadeDeAdultos(quartoEscolhidoDTO.qtdAdultos);
            quartoTarifado.definirQuantidadeDeCriancas(quartoEscolhidoDTO.qtdCriancas);
            quartoTarifado.definirTotalAfterTax(quartoEscolhidoDTO.totalAfterTax);
	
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
        entradaUseCase.definirDataDeCheckIn(Date.valueOf(entradaController.dataDeCheckIn.substringBefore('T')));
        entradaUseCase.definirDataDeCheckOut(Date.valueOf(entradaController.dataDeCheckOut.substringBefore('T')));
        entradaUseCase.definirCodigoDoHotel(entradaController.codigoDoHotel);
        entradaUseCase.definirHospedesDosQuartos(converterHospedesDosQuartos(entradaController.hospedesDosQuartos));
        entradaUseCase.definirQuartosTarifados(converterQuartosTarifados(entradaController.quartosEscolhidos));
        entradaUseCase.definirMapaAssinaturasAtivas(converterAssinaturasAtivas(entradaController.assinaturasAtivas));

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
        @AuraEnabled public Integer quantidadeDeDiarias {get; set;}
        @AuraEnabled public Integer quantidadeParcelasComplemento {get; set;}
        @AuraEnabled public Decimal valorTotalComplemento {get; set;}
        @AuraEnabled public Date dataProximoVencimento {get; set;}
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

    public class HospedesDTO {
        @AuraEnabled public List<HospedeDTO> hospedes { get; set; }
    }
    
    public class HospedeDTO {
        @AuraEnabled public String Name { get; set; }
        @AuraEnabled public Integer Idade { get; set; }
        @AuraEnabled public String TelefoneContato { get; set; }
        @AuraEnabled public Date DataNascimento { get; set; }
        @AuraEnabled public String Cpf { get; set; }
    }

    public class QuartosEscolhidosDTO
    {
        @AuraEnabled public Integer idDoQuarto           {get; set;}
        @AuraEnabled public Integer idDaTarifa           {get; set;}
        @AuraEnabled public Integer quantidade           {get; set;}
        @AuraEnabled public String  politica             {get; set;}
        @AuraEnabled public String  regimeAlimentacao    {get; set;}
        @AuraEnabled public String  extrasIncluidos      {get; set;}
        @AuraEnabled public Integer roomStayCandidateRPH {get; set;}
        @AuraEnabled public Integer qtdAdultos           {get; set;}
        @AuraEnabled public Integer qtdCriancas          {get; set;}
        @AuraEnabled public Decimal totalAfterTax        {get; set;}
    }

    public class ConfirmarReservaControllerException extends Exception {}    
}