public without sharing class AgregarInformacoesDeCobrancaUseCase {

    Data data;
    Account conta;
    Case casoAbertoDeCobranca;
    public Boolean possuiCasoDeCobrancaAberto;
    public Boolean faturaJaAgregada;
    CaseRepository caseRepo;

    public AgregarInformacoesDeCobrancaUseCase() {}

    public AgregarInformacoesDeCobrancaUseCase(String jsonWebHook, Account conta) {
        this.data = (Data) JSON.deserialize(jsonWebHook, Data.class);
        System.debug('Data do agregador::: ' + this.data);
        System.debug('Conta do agregador::: ' + conta);
        this.conta = conta;
        this.caseRepo = new CaseRepository();
        this.casoAbertoDeCobranca = caseRepo.obterCasoNaoFinalizadoCobrancaManualPor(conta.Id);
        System.debug('Caso aberto de cobrança::: ' + this.casoAbertoDeCobranca);
        this.possuiCasoDeCobrancaAberto = possuiCasoDeCobrancaAberto();
        System.debug('Possui caso aberto de cobrança::: ' + possuiCasoDeCobrancaAberto);
        this.faturaJaAgregada = verificarFaturaJaAgregada();
        System.debug('Fatura já foi agregada::: ' + faturaJaAgregada);
    }

    public Boolean possuiCasoDeCobrancaAberto() {
        return casoAbertoDeCobranca != null ? true : false;
    }

    public Boolean verificarFaturaJaAgregada() {

        if (casoAbertoDeCobranca != null) {

            // List<String> faturasInadimplentesIds = casoAbertoDeCobranca.Ids_Faturas_Inadimplentes_Vindi__c?.split(',');
            String faturaId = data.bill != null ? data.bill.id : data.charge.bill.id;
            System.debug('Fatura Id na checagem de já agregado::: ' + faturaId);
            System.debug('Ids vinculados:::: ' + casoAbertoDeCobranca.Ids_Faturas_Inadimplentes_Vindi__c);

            return casoAbertoDeCobranca.Ids_Faturas_Inadimplentes_Vindi__c?.contains(faturaId); 
                       
        } else {
            return false;
        }        
    }

    public void agregarInformacoesDeCobranca() {

        Date vencimentoDaFatura = data.charge.due_at.date();

        casoAbertoDeCobranca.QuantidadeDeFaturas__c += 1;
        casoAbertoDeCobranca.ValorTotalEmAtraso__c += Decimal.valueOf(data.charge.amount);
        casoAbertoDeCobranca.Ids_Faturas_Inadimplentes_Vindi__c += data.charge.bill.id + '#' + String.valueOf(vencimentoDaFatura).removeEnd(' 00:00:00') + ',';
        casoAbertoDeCobranca.VencimentoDaFaturaMaisAntiga__c = vencimentoDaFatura < casoAbertoDeCobranca.VencimentoDaFaturaMaisAntiga__c ? vencimentoDaFatura : casoAbertoDeCobranca.VencimentoDaFaturaMaisAntiga__c;

        criarPostagemNoChatter('Cobrança');

        update casoAbertoDeCobranca;
    }

    public void deduzirInformacoesDeCobranca() {

        casoAbertoDeCobranca.QuantidadeDeFaturas__c -= 1;
        casoAbertoDeCobranca.ValorTotalEmAtraso__c -= Decimal.valueOf(data.bill.amount);

        if (casoAbertoDeCobranca.QuantidadeDeFaturas__c == 0 && casoAbertoDeCobranca.ValorTotalEmAtraso__c == 0) {
            casoAbertoDeCobranca.Status = CasePickListsValues.FINALIZADO;
        }

        atualizarVencimentoMaisAntigo();

        criarPostagemNoChatter('Pagamento');

        update casoAbertoDeCobranca;
    }

    public void atualizarVencimentoMaisAntigo() {

        List<String> faturasInadimplentes = casoAbertoDeCobranca.Ids_Faturas_Inadimplentes_Vindi__c.split(',');

        Map<String, String> vencimentosPorFatura = new Map<String, String>();

        for (String faturaInadimplente : faturasInadimplentes) {
            vencimentosPorFatura.put(faturaInadimplente.substringBefore('#'), faturaInadimplente.substringAfter('#'));
        }

        String idToRemove = data.bill.id + '#' + vencimentosPorFatura.get(data.bill.id) + ',';

        casoAbertoDeCobranca.Ids_Faturas_Inadimplentes_Vindi__c = casoAbertoDeCobranca.Ids_Faturas_Inadimplentes_Vindi__c.remove(idToRemove);

        vencimentosPorFatura.remove(data.bill.id);

        Date vencimentoDaFaturaMaisAntiga;

        for (String vencimento : vencimentosPorFatura.values()) {
            if (vencimentoDaFaturaMaisAntiga == null) {
                vencimentoDaFaturaMaisAntiga = Date.valueOf(vencimento);
            } else if (Date.valueOf(vencimento) < vencimentoDaFaturaMaisAntiga) {
                vencimentoDaFaturaMaisAntiga = Date.valueOf(vencimento);
            }
        }

        casoAbertoDeCobranca.VencimentoDaFaturaMaisAntiga__c = vencimentoDaFaturaMaisAntiga;
    }

    public void criarPostagemNoChatter(String tipo) {

        String faturaId = data.bill != null ? data.bill.id : data.charge.bill.id;

        ChatterPostParaUsuarioConvidado__e event = new ChatterPostParaUsuarioConvidado__e();

        if (tipo == 'Cobrança') {            
            event.ParentId__c                        = casoAbertoDeCobranca.Id;
            event.Fatura_Id__c                       = faturaId;
            event.Data_de_Vencimento__c              = data.charge.due_at.date();
            event.Valor__c                           = data.charge.amount;
            event.Status__c                          = 'Vencido';            
        } else {
            event.ParentId__c                        = casoAbertoDeCobranca.Id;
            event.Fatura_Id__c                       = faturaId;
            event.Data_de_Vencimento__c              = data.bill.created_at.date();
            event.Valor__c                           = data.bill.amount;
            event.Status__c                          = 'Pagamento Efetuado';
        }

        Database.SaveResult result = EventBus.publish(event);       
    }

    public void inserirPostagemDoChatter(List<ChatterPostParaUsuarioConvidado__e> eventos) {

        List<FeedItem> feedItems = new List<FeedItem>();

        String dataDeVencimentoOuPagamento;
        String numeroDaFatura;

        for (ChatterPostParaUsuarioConvidado__e evento : eventos) {

            dataDeVencimentoOuPagamento = evento.Status__c == 'Vencido' ? 'Data de Vencimento' : 'Data do Pagamento';
            numeroDaFatura = evento.Status__c == 'Vencido' ? 'Número da Fatura em Aberto' : 'Número da Fatura Paga';

            FeedItem feed = new FeedItem();
            feed.ParentId = evento.ParentId__c;
            feed.IsRichText = true;
            feed.Body = '<b>' + dataDeVencimentoOuPagamento + ': </b>' + String.valueOf(evento.Data_de_Vencimento__c.format('dd/MM/yyyy')) + '<p></p>'+
                    '<b>' + numeroDaFatura + ': </b>' + evento.Fatura_Id__c + '<p></p>' +
                    '<b> Valor da Fatura: </b>' + Decimal.valueOf(evento.Valor__c).setScale(2) + '<p></p>' +
                    '<b> Status: </b>' + evento.Status__c;
            
            feedItems.add(feed);
        }

        insert feedItems;
    }

    public class Data {
        public Charge charge { get; set; }
        public Bill bill { get; set; }
        public String id { get; set; }
    }

    public class Charge {
        public String amount { get; set; }
        public Datetime due_at { get; set; }
        public Bill bill { get; set; }
    }

    public class Bill {
        public String id { get; set; }
        public String amount { get; set; }
        public Datetime created_at { get; set; }
        public List<Charge> charges { get; set; }
    }
}