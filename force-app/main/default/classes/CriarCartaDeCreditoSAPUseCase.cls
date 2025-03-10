/**
 * UseCase utilizada para realizar chamada na API /CreditNotes no SAP.
 * Ela é utilizada para 2 cenários:
 *  1 - Para criação de carta de crédito SF -> SAP
 *  2 - Para realizar estorno (RI) das diárias que estão sendo reduzidas 
 * Autor: Leonardo Barão
 * Data: 30/12/2024
 */
public class CriarCartaDeCreditoSAPUseCase {
    Carta_de_Credito__c cartaCredito;
    Item_de_manutencao__c itemDeManutencaoDiariasReduzidas;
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

    public CriarCartaDeCreditoSAPUseCase(Item_de_manutencao__c itemDiariasReduzidas, Log log, TokenSAP token) {
        this(log, token);
        this.itemDeManutencaoDiariasReduzidas = itemDiariasReduzidas;
        this.contaId = this.itemDeManutencaoDiariasReduzidas.Conta__c;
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

        if (this.cartaCredito != null) {
            item.UnitPrice = this.cartaCredito.Valor_inicial__c;

            request.JournalMemo = String.format('Crédito gerado por manutenção de assinatura [{0}]', new String[] { this.cartaCredito.Caso__r.Assunto_do_Caso__c });
            request.CardCode = this.cartaCredito.Conta__r.Id_SAP_txt__c ?? this.cartaCredito.Conta__r.Id_SAP__c;
            request.DocDate = String.valueOf(this.cartaCredito.Data_de_emissao__c);
            request.DocDueDate = String.valueOf(this.cartaCredito.Data_de_validade__c);
        } else if (this.itemDeManutencaoDiariasReduzidas != null) {
            item.UnitPrice = this.itemDeManutencaoDiariasReduzidas.ValorLiquido__c / this.itemDeManutencaoDiariasReduzidas.Quantidade__c;
            item.Quantity = this.itemDeManutencaoDiariasReduzidas.Quantidade__c.intValue();

            request.JournalMemo = String.format('Estorno de {0} diária(s) reduzida(s) gerado por manuntenção de assinatura [{1}]', 
                                                    new String[] { this.itemDeManutencaoDiariasReduzidas.Quantidade__c.intValue().toString(), 
                                                                    this.itemDeManutencaoDiariasReduzidas.Assunto__r.Name 
                                                    });
            request.CardCode = this.itemDeManutencaoDiariasReduzidas.Conta__r.Id_SAP_txt__c ?? this.itemDeManutencaoDiariasReduzidas.Conta__r.Id_SAP__c;
            request.DocDate = String.valueOf(Date.today());
            request.DocDueDate = String.valueOf(Date.today());
        }

        request.DocumentLines = new List<CriarCartaDeCreditoSAPCallout.DocumentoDoCorpoDaRequisicao> { item };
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
            } else if (this.itemDeManutencaoDiariasReduzidas != null) {
                this.itemDeManutencaoDiariasReduzidas.DocEntry__c = response.obterDocEntry().toString();
                this.itemDeManutencaoDiariasReduzidas.DocNum__c = response.obterDocNum().toString();
                this.itemDeManutencaoDiariasReduzidas.TransNum__c = response.obterTransNum().toString();
            }
        }
    }

    public Carta_de_Credito__c obterCartaDeCreditoAtualizada() {
        return this.cartaCredito;
    }
}