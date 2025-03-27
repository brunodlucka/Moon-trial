/**
 * UseCase utilizada para realizar chamada na API /CreditNotes no SAP.
 * Ela é utilizada para 2 cenários:
 *  1 - Para criação de carta de crédito SF -> SAP
 *  2 - Para realizar estorno (RI) das diárias que estão sendo reduzidas ou não utilizadas no cancelamento
 * Autor: Leonardo Barão
 * Data: 30/12/2024
 */
public class CriarCartaDeCreditoSAPUseCase {
    Carta_de_Credito__c cartaCredito;
    Item_de_manutencao__c itemDeManutencaoDiarias;
    Id contaId;

    CartaDeCreditoRepository cartaCreditoRepo;
    CriarCartaDeCreditoSAPCallout cartaCreditoSAPCallout;

    Log log;
    TokenSAP token;

    Boolean persistir = false;

    public CriarCartaDeCreditoSAPUseCase(Log log, TokenSAP token) {
        if (log == null) {
            this.log = new Log();
            this.persistir = true;
        } else { this.log = log; }
        
        this.token = token ?? new TokenSAP(this.log);
        this.cartaCreditoRepo = new CartaDeCreditoRepository();
        this.cartaCreditoSAPCallout = new CriarCartaDeCreditoSAPCallout(this.log, this.token);
    }

    public CriarCartaDeCreditoSAPUseCase(Id cartaCreditoId, Log log, TokenSAP token) {
        this(log, token);
        this.cartaCredito = this.cartaCreditoRepo.obterPorId(cartaCreditoId);
        this.contaId = this.cartaCredito.Conta__c;
    }

    public CriarCartaDeCreditoSAPUseCase(Carta_de_Credito__c cartaDeCredito, Log log, TokenSAP token) {
        this(log, token);
        this.cartaCredito = cartaDeCredito;
        this.contaId = this.cartaCredito.Conta__c;
    }

    public CriarCartaDeCreditoSAPUseCase(Item_de_manutencao__c itemDeManutencaoDiarias, Log log, TokenSAP token) {
        this(log, token);
        this.itemDeManutencaoDiarias = itemDeManutencaoDiarias;
        this.contaId = this.itemDeManutencaoDiarias.Conta__c;
    }

    public CriarCartaDeCreditoSAPUseCase(Carta_de_Credito__c cartaDeCredito, Item_de_manutencao__c itemDeManutencaoDiarias, Log log, TokenSAP token) {
        this(log, token);
        this.cartaCredito = cartaDeCredito;
        this.itemDeManutencaoDiarias = itemDeManutencaoDiarias;
        this.contaId = this.itemDeManutencaoDiarias.Conta__c;
    }

    public void executar() {
        try {
            criarCartaDeCreditoNoSAP();
        } catch (Exception ex) {
            this.log.excecaoSemSalvar(ex);
        } finally {
            if (this.persistir) {
                this.log.setContaId(this.contaId);
                this.log.salvar();
            }
        }
    }

    private void criarCartaDeCreditoNoSAP() {
        CriarCartaDeCreditoSAPCallout.DocumentoDoCorpoDaRequisicao item = new CriarCartaDeCreditoSAPCallout.DocumentoDoCorpoDaRequisicao();
        CriarCartaDeCreditoSAPCallout.CorpoDaRequisicao request = new CriarCartaDeCreditoSAPCallout.CorpoDaRequisicao();
        request.DocumentLines = new List<CriarCartaDeCreditoSAPCallout.DocumentoDoCorpoDaRequisicao>();

        if (this.cartaCredito != null && this.itemDeManutencaoDiarias != null) {
            request.JournalMemo = String.format('Crédito e estorno de {0} diária(s) gerado por manuntenção de assinatura - {1} [{2}]', 
                                                new String[] { this.itemDeManutencaoDiarias.Quantidade__c.intValue().toString(), 
                                                                this.itemDeManutencaoDiarias.Assinatura__r.Name,
                                                                this.itemDeManutencaoDiarias.Assunto__r.Name 
                                                });
            request.CardCode = this.itemDeManutencaoDiarias.Conta__r.Id_SAP_txt__c ?? this.itemDeManutencaoDiarias.Conta__r.Id_SAP__c;
            request.DocDate = String.valueOf(Date.today());
            request.DocDueDate = String.valueOf(Date.today());

            // valor de credito
            item = new CriarCartaDeCreditoSAPCallout.DocumentoDoCorpoDaRequisicao();
            item.UnitPrice = this.cartaCredito.Valor_inicial__c;
            item.Quantity = 1;
            item.Usage = 18;
            request.DocumentLines.add(item);

            // item do estorno das diarias reduzidas proporcional
            item = new CriarCartaDeCreditoSAPCallout.DocumentoDoCorpoDaRequisicao();
            item.UnitPrice = this.itemDeManutencaoDiarias.Valor__c;
            item.Quantity = this.itemDeManutencaoDiarias.Quantidade__c.intValue();
            item.Usage = 22;
            request.DocumentLines.add(item);
        } else if (this.cartaCredito != null) {
            item.UnitPrice = this.cartaCredito.Valor_inicial__c;

            request.JournalMemo = String.format('Crédito gerado por manutenção de assinatura [{0}]', new String[] { this.cartaCredito.Caso__r.Assunto_do_Caso__c });
            request.CardCode = this.cartaCredito.Conta__r.Id_SAP_txt__c ?? this.cartaCredito.Conta__r.Id_SAP__c;
            request.DocDate = String.valueOf(this.cartaCredito.Data_de_emissao__c);
            request.DocDueDate = String.valueOf(this.cartaCredito.Data_de_validade__c);

            request.DocumentLines = new List<CriarCartaDeCreditoSAPCallout.DocumentoDoCorpoDaRequisicao> { item };
        } else if (this.itemDeManutencaoDiarias != null) {
            request.JournalMemo = String.format('Estorno de {0} diária(s) não utilizada(s) gerado por cancelamento de assinatura - {1}', 
                                                new String[] { 
                                                    this.itemDeManutencaoDiarias.Quantidade__c.intValue().toString(),
                                                    this.itemDeManutencaoDiarias.Assinatura__r.Name
                                                });
            request.CardCode = this.itemDeManutencaoDiarias.Conta__r.Id_SAP_txt__c ?? this.itemDeManutencaoDiarias.Conta__r.Id_SAP__c;
            request.DocDate = String.valueOf(Date.today());
            request.DocDueDate = String.valueOf(Date.today());

            // item do estorno das diarias reduzidas proporcional
            item = new CriarCartaDeCreditoSAPCallout.DocumentoDoCorpoDaRequisicao();
            item.UnitPrice = this.itemDeManutencaoDiarias.Valor__c;
            item.Quantity = this.itemDeManutencaoDiarias.Quantidade__c.intValue();
            item.Usage = 22;
            request.DocumentLines.add(item);
        }
        
        executarIntegracaoDeCreditNotes(request);
    }

    private void executarIntegracaoDeCreditNotes(CriarCartaDeCreditoSAPCallout.CorpoDaRequisicao requisicao) {
        CriarCartaDeCreditoSAPCallout.CorpoDaRespostaInterface response = this.cartaCreditoSAPCallout.criarCreditNotes(requisicao);

        if (response.obterDocEntry() != null) {
            if (this.cartaCredito != null) {
                this.cartaCredito.DocEntry_SAP__c = response.obterDocEntry().toString();
                this.cartaCredito.TransNum_SAP__c = response.obterTransNum().toString();
                this.cartaCredito.Criado_No_SAP__c = true;

                if (this.persistir) this.cartaCreditoRepo.atualizar(this.cartaCredito);
            } 
            if (this.itemDeManutencaoDiarias != null) {
                this.itemDeManutencaoDiarias.DocEntry__c = response.obterDocEntry().toString();
                this.itemDeManutencaoDiarias.DocNum__c = response.obterDocNum().toString();
                this.itemDeManutencaoDiarias.TransNum__c = response.obterTransNum().toString();
            }
        }
    }

    public Carta_de_Credito__c obterCartaDeCreditoAtualizada() {
        return this.cartaCredito;
    }
}