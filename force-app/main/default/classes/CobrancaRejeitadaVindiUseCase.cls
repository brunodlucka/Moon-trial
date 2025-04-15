//Teste: BatchCobrancaRejeitadaVindiTest
public class CobrancaRejeitadaVindiUseCase implements Queueable {
    
    private List<CobrancaRejeitadaVindi__b> cobrancasRejeitadasVindiParaExcluir;

    public CobrancaRejeitadaVindiUseCase(List<CobrancaRejeitadaVindi__b> cobrancasRejeitadasVindi) {
       this.cobrancasRejeitadasVindiParaExcluir = cobrancasRejeitadasVindi;
    }

    public CobrancaRejeitadaVindiUseCase() {}

    public void execute(QueueableContext context) {
        try {
            if(!Test.isRunningTest()) Database.deleteImmediate(cobrancasRejeitadasVindiParaExcluir);
            System.debug('Registros deletados com sucesso.');
        } catch (Exception e) {
            System.debug('Erro ao deletar registros: ' + e.getMessage());
        }
    }

    // public Map<Id, List<String>> obterMapaDeFaturasAgregadasPorConta(List<CobrancaRejeitadaVindi__b> cobrancasRejeitadasLista) {

    //     Set<Id> contasIds = new Set<Id>();
    //     for (CobrancaRejeitadaVindi__b cobranca : cobrancasRejeitadasLista) {
    //         contasIds.add(cobranca.Conta__r.Id);
    //     }

    //     List<Case> casosAbertosDeCobranca = caseRepo.obterCasosNaoFinalizadosCobrancaManualPor(contasIds);

    //     Map<Id, List<String>> faturasAgregadasPorContaMap = new Map<Id, List<String>>();

    //     for (Case casoAbertoDeCobranca : casosAbertosDeCobranca) {

    //         if (!faturasAgregadasPorContaMap.containsKey(casoAbertoDeCobranca.AccountId)) {
    //             faturasAgregadasPorContaMap.put(casoAbertoDeCobranca.AccountId, new List<String>());
    //         }

    //         List<String> listaDeFaturasAgregadas = casoAbertoDeCobranca.Ids_Faturas_Inadimplentes_Vindi__c.split(',');

    //         for (String faturaAgregada : listaDeFaturasAgregadas) {
    //             faturasAgregadasPorContaMap.get(casoAbertoDeCobranca.AccountId).add(faturaAgregada.substringBefore('#'));
    //         }
    //     }

    //     return faturasAgregadasPorContaMap;
    // }

    public void criarCasoDeInadimplencia(List<CobrancaRejeitadaVindi__b> cobrancasRejeitadasLista) {
        List<CobrancaRejeitadaVindi__b> registrosParaExcluir = new List<CobrancaRejeitadaVindi__b>();
        AdministracaodeAssuntosRepository admAssuntoRepo     = new AdministracaodeAssuntosRepository();
        Map<String,Protocolo__c> protocoloMap                = new Map<String,Protocolo__c>();
        Map<String,Case> casosMap                            = new Map<String,Case>();
        
        ContactRepository contactRepo = new ContactRepository();
        CaseRepository caseRepo       = new CaseRepository();
        Set<Id> contasIds             = new Set<Id>();
        List<Case> casos              = new List<Case>();

        Administracao_de_Assuntos__c assunto = admAssuntoRepo.obterPor(WebHookEventType.CHARGE_REJECTED);
        Id filaId = new FilaRepository().obterFila('Fila Cobrança', 'Case').QueueId;

        // Map<Id, List<String>> faturasAgregadasPorContaMap = obterMapaDeFaturasAgregadasPorConta(cobrancasRejeitadasLista);

        for(CobrancaRejeitadaVindi__b cobranca : cobrancasRejeitadasLista) {

            // AgregarInformacoesDeCobrancaUseCase.Charge charge = new AgregarInformacoesDeCobrancaUseCase.Charge();
            // System.debug('Charge antes de preencher::: ' + charge);
            // charge.bill.id = cobranca.IdVindiFatura__c;
            // charge.amount  = String.valueOf(cobranca.ValorDaFatura__c);
            // charge.due_at  = cobranca.VencimentoDaFatura__c.date();
            // System.debug('Charge depois de preencher::: ' + charge);

            AgregarInformacoesDeCobrancaUseCase.Data data = new AgregarInformacoesDeCobrancaUseCase.Data();
            System.debug('CobrancaRejeitadaVindiUseCase DATA antes de preencher::: ' + data);
            data.charge.bill.id = cobranca.IdVindiFatura__c;
            data.charge.amount  = String.valueOf(cobranca.ValorDaFatura__c);
            data.charge.due_at  = cobranca.VencimentoDaFatura__c.date();

            System.debug('CobrancaRejeitadaVindiUseCase DATA depois de preencher::: ' + data);

            AgregarInformacoesDeCobrancaUseCase agregador = new AgregarInformacoesDeCobrancaUseCase(data, cobranca.Conta__r.Id);

            if (agregador.possuiCasoDeCobrancaAberto) {
                if (agregador.faturaJaAgregada) {
                    System.debug('CobrancaRejeitadaVindiUseCase continue');
                    continue;
                } else {
                    System.debug('CobrancaRejeitadaVindiUseCase entrou para agregar');
                    agregador.agregarInformacoesDeCobranca();
                    adicionarRegistroParaExclusao(registrosParaExcluir, cobranca.IdVindiFatura__c);
                }
            } else {
                System.debug('CobrancaRejeitadaVindiUseCase entrou para criar caso');

                contasIds.add(cobranca.Conta__r.Id);            
    
                Protocolo__c protocoloInadimplencia = new Protocolo__c();
                protocoloInadimplencia.Conta__c = cobranca.Conta__r.Id;
                protocoloMap.put(cobranca.Conta__r.Id,protocoloInadimplencia);
    
                Case casoInadimplencia    = new Case();
    
                casoInadimplencia.Status                             = CasePickListsValues.NOVO;
                casoInadimplencia.Origin                             = CasePickListsValues.AUTOMATICO;
                casoInadimplencia.Tipo_de_atendimento__c             = CasePickListsValues.ATIVO;
                casoInadimplencia.Categoria__c                       = CasePickListsValues.AUTOMATICO;
                casoInadimplencia.RecordTypeId                       = CasoTipoDeRegistro.COBRANCA;
                casoInadimplencia.Assunto__c                         = assunto.Id;
                casoInadimplencia.AccountId                          = cobranca.Conta__r.Id;
                casoInadimplencia.Id_Fatura_Vindi__c                 = cobranca.IdVindiFatura__c;
                casoInadimplencia.Valor_da_Fatura__c                 = cobranca.ValorDaFatura__c;
                casoInadimplencia.Vencimento_da_fatura__c            = cobranca.VencimentoDaFatura__c.date();
                casoInadimplencia.Forma_de_pagamento__c              = cobranca.FormaDePagamento__c;
                casoInadimplencia.Description                        = cobranca.MensagemDoGateway__c;
                casoInadimplencia.OwnerId                            = filaId;
                casoInadimplencia.QuantidadeDeFaturas__c             = 1;
                casoInadimplencia.ValorTotalEmAtraso__c              = cobranca.ValorDaFatura__c;
                casoInadimplencia.VencimentoDaFaturaMaisAntiga__c    = cobranca.VencimentoDaFatura__c.date();
                casoInadimplencia.Ids_Faturas_Inadimplentes_Vindi__c = cobranca.IdVindiFatura__c + '#' + String.valueOf(cobranca.VencimentoDaFatura__c.date()).removeEnd(' 00:00:00') + ',';
    
                casos.add(casoInadimplencia);

                adicionarRegistroParaExclusao(registrosParaExcluir, cobranca.IdVindiFatura__c);
    
                // CobrancaRejeitadaVindi__b registroParaExcluir = new CobrancaRejeitadaVindi__b();
                // registroParaExcluir.IdVindiFatura__c = cobranca.IdVindiFatura__c;
                // registrosParaExcluir.add(registroParaExcluir);
            }
        }

        Map<String, Contact> contatoMap = contactRepo.obterMapPorIdsConta(contasIds);
        List<Case> casosAbertos = caseRepo.obterCasosNaoFinalizadosCobrancaManualPor(contasIds);

        for(Case caso : casosAbertos){
            casosMap.put(caso.AccountId, caso);
        }

        try {
            new ProtocoloRepository().cadastrar(protocoloMap.values());

            for(Case caso : casos){

                if(contatoMap != null){
                    caso.ContactId = contatoMap.get(caso.AccountId)?.Id;   
                }

                if(casosMap.get(caso.AccountId) != null){
                    caso.Protocolo__c = casosMap.get(caso.AccountId).Protocolo__c;
                    caso.OwnerId      = casosMap.get(caso.AccountId).OwnerId;
                }

                caso.Protocolo__c = caso.Protocolo__c == null ? protocoloMap.get(caso.AccountId)?.Id : caso.Protocolo__c;                
            }

            caseRepo.cadastrar(casos);

        } catch (Exception ex) {
            Log log = new Log();
            log.excecao(ex);
        } finally{
            enfileirarExclusaoDeRegistros(registrosParaExcluir);
        }
    }

    public static void adicionarRegistroParaExclusao(List<CobrancaRejeitadaVindi__b> registrosParaExcluir, String idVindiFatura) {
        CobrancaRejeitadaVindi__b registroParaExcluir = new CobrancaRejeitadaVindi__b();
        registroParaExcluir.IdVindiFatura__c = idVindiFatura;
        registrosParaExcluir.add(registroParaExcluir);

    }

    public void buscarRegistrosDeCobrancaParaExcluir(String idFatura){
        List<CobrancaRejeitadaVindi__b> cobrancaRejeitadaLista = [SELECT IdVindiFatura__c FROM CobrancaRejeitadaVindi__b WHERE IdVindiFatura__c = :idFatura];

        if(cobrancaRejeitadaLista.size() > 0) enfileirarExclusaoDeRegistros(cobrancaRejeitadaLista);
    }

    private void enfileirarExclusaoDeRegistros(List<CobrancaRejeitadaVindi__b> cobrancasRejeitadasLista){
        System.enqueueJob(new CobrancaRejeitadaVindiUseCase(cobrancasRejeitadasLista));
    }

    public Boolean possuiRegistroCobrancaRejeitadaVindi(String idVindi) {
        List<CobrancaRejeitadaVindi__b> cobrancaRegeitadaVindi = [SELECT IdVindiFatura__c FROM CobrancaRejeitadaVindi__b WHERE IdVindiFatura__c = :idVindi];
        return (cobrancaRegeitadaVindi.size() > 0);
    }
}