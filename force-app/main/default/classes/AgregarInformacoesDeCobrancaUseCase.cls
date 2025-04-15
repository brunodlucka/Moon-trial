public without sharing class AgregarInformacoesDeCobrancaUseCase {

    Data data;
    // Account conta;
    public Case casoAbertoDeCobranca;
    public Boolean possuiCasoDeCobrancaAberto;
    public Boolean faturaJaAgregada;
    String faturaParaAgregar;
    CaseRepository caseRepo;

    public AgregarInformacoesDeCobrancaUseCase() {}

    public AgregarInformacoesDeCobrancaUseCase(AgregarInformacoesDeCobrancaUseCase.Data data, Id contaId) {
        this.data = data;
        this.caseRepo = new CaseRepository();
        this.casoAbertoDeCobranca = caseRepo.obterCasoNaoFinalizadoCobrancaManualPor(contaId);
        this.possuiCasoDeCobrancaAberto = possuiCasoDeCobrancaAberto();
        this.faturaJaAgregada = verificarFaturaJaAgregada();
    }

    // public AgregarInformacoesDeCobrancaUseCase(Id contaId, String faturaId) {
    //     this.caseRepo = new CaseRepository();
    //     this.casoAbertoDeCobranca = caseRepo.obterCasoNaoFinalizadoCobrancaManualPor(contaId);
    //     this.possuiCasoDeCobrancaAberto = possuiCasoDeCobrancaAberto();
    //     this.faturaParaAgregar = faturaId;
    //     this.faturaJaAgregada = verificarFaturaJaAgregada();
    // }

    public AgregarInformacoesDeCobrancaUseCase(String jsonWebHook, Id contaId) {
        this.data = (Data) JSON.deserialize(jsonWebHook, Data.class);
        System.debug('DATA::: ' + data);
        // this.conta = conta;
        this.caseRepo = new CaseRepository();
        this.casoAbertoDeCobranca = caseRepo.obterCasoNaoFinalizadoCobrancaManualPor(contaId);
        System.debug('casoAbertoDeCobranca::: ' + casoAbertoDeCobranca);
        this.possuiCasoDeCobrancaAberto = possuiCasoDeCobrancaAberto();
        System.debug('possuiCasoDeCobrancaAberto::: ' + possuiCasoDeCobrancaAberto);
        this.faturaJaAgregada = verificarFaturaJaAgregada();
        System.debug('faturaJaAgregada::: ' + faturaJaAgregada);
    }

    public Boolean possuiCasoDeCobrancaAberto() {
        return casoAbertoDeCobranca != null ? true : false;
    }

    public Boolean verificarFaturaJaAgregada() {

        if (casoAbertoDeCobranca != null) {

            // List<String> faturasInadimplentesIds = casoAbertoDeCobranca.Ids_Faturas_Inadimplentes_Vindi__c?.split(',');
            String faturaId = data?.bill?.id != null ? data.bill.id : data.charge.bill.id;
            System.debug('Fatura Id sendo verificada::: ' + faturaId);
            System.debug('Campo de faturas já agregadas::: ' + casoAbertoDeCobranca.Ids_Faturas_Inadimplentes_Vindi__c);
            
            if (casoAbertoDeCobranca.Ids_Faturas_Inadimplentes_Vindi__c != null) {
                return casoAbertoDeCobranca.Ids_Faturas_Inadimplentes_Vindi__c?.contains(faturaId);
            } else {
                return false;
            }

             
                       
        } else {
            return false;
        }        
    }

    public void agregarInformacoesDeCobranca() {

        System.debug('Entrou para agregar cobrança');

        Date vencimentoDaFatura = data.charge.due_at.date();

        casoAbertoDeCobranca.QuantidadeDeFaturas__c += 1;
        casoAbertoDeCobranca.ValorTotalEmAtraso__c += Decimal.valueOf(data.charge.amount);
        casoAbertoDeCobranca.Ids_Faturas_Inadimplentes_Vindi__c += data.charge.bill.id + '#' + String.valueOf(vencimentoDaFatura).removeEnd(' 00:00:00') + ',';
        casoAbertoDeCobranca.VencimentoDaFaturaMaisAntiga__c = vencimentoDaFatura < casoAbertoDeCobranca.VencimentoDaFaturaMaisAntiga__c ? vencimentoDaFatura : casoAbertoDeCobranca.VencimentoDaFaturaMaisAntiga__c;

        criarPostagemNoChatter('Cobrança');

        update casoAbertoDeCobranca;
    }

    // public void agregarInformacoesDeCobranca(Date vencimento, Decimal valor, String idVindi) {

    //     Date vencimentoDaFatura = vencimento;

    //     casoAbertoDeCobranca.QuantidadeDeFaturas__c += 1;
    //     casoAbertoDeCobranca.ValorTotalEmAtraso__c += Decimal.valueOf(valor);
    //     casoAbertoDeCobranca.Ids_Faturas_Inadimplentes_Vindi__c += idVindi + '#' + String.valueOf(vencimentoDaFatura).removeEnd(' 00:00:00') + ',';
    //     casoAbertoDeCobranca.VencimentoDaFaturaMaisAntiga__c = vencimentoDaFatura < casoAbertoDeCobranca.VencimentoDaFaturaMaisAntiga__c ? vencimentoDaFatura : casoAbertoDeCobranca.VencimentoDaFaturaMaisAntiga__c;

    //     criarPostagemNoChatter('Cobrança');

    //     update casoAbertoDeCobranca;
    // }

    public void cancelarInformacoesDeCobranca() {

        System.debug('Entrou para cancelar cobrança');

        casoAbertoDeCobranca.QuantidadeDeFaturas__c -= 1;
        casoAbertoDeCobranca.ValorTotalEmAtraso__c -= Decimal.valueOf(data.bill.charges[0].amount);

        if (casoAbertoDeCobranca.QuantidadeDeFaturas__c == 0 && casoAbertoDeCobranca.ValorTotalEmAtraso__c == 0) {
            casoAbertoDeCobranca.Status = CasePickListsValues.FINALIZADO;
        }

        atualizarVencimentoMaisAntigo();

        criarPostagemNoChatter('Fatura Cancelada');

        update casoAbertoDeCobranca;
    }

    public void deduzirInformacoesDeCobranca() {

        System.debug('Entrou para deduzir cobrança');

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

        System.debug('Entrou para postar no chatter');

        String faturaId = data?.bill?.id != null ? data.bill.id : data.charge.bill.id;

        ChatterPostParaUsuarioConvidado__e event = new ChatterPostParaUsuarioConvidado__e();

        if (tipo == 'Cobrança') {            
            event.ParentId__c                        = casoAbertoDeCobranca.Id;
            event.Fatura_Id__c                       = faturaId;
            event.Data_de_Vencimento__c              = data.charge.due_at.date();
            event.Valor__c                           = data.charge.amount;
            event.Status__c                          = 'Vencido';            
        } else if (tipo == 'Pagamento') {
            event.ParentId__c                        = casoAbertoDeCobranca.Id;
            event.Fatura_Id__c                       = faturaId;
            event.Data_de_Vencimento__c              = data.bill.created_at.date();
            event.Valor__c                           = data.bill.amount;
            event.Status__c                          = 'Pagamento Efetuado';
        } else {
            event.ParentId__c                        = casoAbertoDeCobranca.Id;
            event.Fatura_Id__c                       = faturaId;
            event.Data_de_Vencimento__c              = data.bill.created_at.date();
            event.Valor__c                           = data.bill.charges[0].amount;
            event.Status__c                          = 'Fatura Cancelada';
        }

        Database.SaveResult result = EventBus.publish(event);       
    }

    public void inserirPostagemDoChatter(List<ChatterPostParaUsuarioConvidado__e> eventos) {

        List<FeedItem> feedItems = new List<FeedItem>();

        // String dataDeVencimentoOuPagamento;
        String dataDoEvento;
        String numeroDaFatura;

        for (ChatterPostParaUsuarioConvidado__e evento : eventos) {            

            switch on evento.Status__c {
                when 'Vencido' {
                    dataDoEvento = 'Data de Vencimento';
                    numeroDaFatura = 'Número da Fatura em Aberto';
                }
                when 'Pagamento Efetuado' {
                    dataDoEvento = 'Data do Pagamento';
                    numeroDaFatura = 'Número da Fatura Paga';
                }
                when 'Fatura Cancelada' {
                    dataDoEvento = 'Data de Cancelamento da Fatura';
                    numeroDaFatura = 'Número da Fatura Cancelada';
                }
            }

            // dataDeVencimentoOuPagamento = evento.Status__c == 'Vencido' ? 'Data de Vencimento' : 'Data do Pagamento';
            // numeroDaFatura = evento.Status__c == 'Vencido' ? 'Número da Fatura em Aberto' : 'Número da Fatura Paga';

            FeedItem feed = new FeedItem();
            feed.ParentId = evento.ParentId__c;
            feed.IsRichText = true;
            feed.Body = '<b>' + dataDoEvento + ': </b>' + String.valueOf(evento.Data_de_Vencimento__c.format('dd/MM/yyyy')) + '<p></p>'+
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
        // public String id { get; set; }

        public Data() {
            this.charge = new AgregarInformacoesDeCobrancaUseCase.Charge();
            this.bill = new AgregarInformacoesDeCobrancaUseCase.Bill();
        }
    }

    public class Charge {
        public String amount { get; set; }
        public Datetime due_at { get; set; }
        public Bill bill { get; set; }

        public Charge() {
            this.amount = null;
            this.due_at = null;
            this.bill = new AgregarInformacoesDeCobrancaUseCase.Bill();
        }
    }

    public class Bill {
        public String id { get; set; }
        public String amount { get; set; }
        public Datetime created_at { get; set; }
        public List<Charge> charges { get; set; }
        // public List<Charge> charges { get; set; }

        public Bill() {
            this.id = null;
            this.amount = null;
            this.created_at = null;
        }
    }
}