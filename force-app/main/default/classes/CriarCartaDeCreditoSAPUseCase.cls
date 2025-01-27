/**
 * UseCase utilizada para criar a carta de crédito no SAP com o seu valor inicial. 
 * Essa classe não tem a responsabilidade de persistência de dados no SF.
 * Autor: Leonardo Barão
 * Data: 30/12/2024
 */
public class CriarCartaDeCreditoSAPUseCase {
    Carta_de_Credito__c cartaCredito;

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
    }

    public CriarCartaDeCreditoSAPUseCase(Carta_de_Credito__c cartaDeCredito, Log log, TokenSAP token) {
        this(log, token);
        this.cartaCredito = cartaDeCredito;
    }

    public void executar() {
        try {
            if (this.cartaCredito == null) { throw new GenericException('Carta de crédito não encontrada!'); }

            criarCartaDeCreditoNoSAP();
        } catch (Exception ex) {
            this.log.excecaoSemSalvar(ex);
        } finally {
            if (this.persistir) {
                this.log.setContaId(this.cartaCredito.Conta__c);
                this.log.salvar();
            }
        }
    }

    private void criarCartaDeCreditoNoSAP() {
        CriarCartaDeCreditoSAPCallout.DocumentoDoCorpoDaRequisicao item = new CriarCartaDeCreditoSAPCallout.DocumentoDoCorpoDaRequisicao();
        item.UnitPrice = this.cartaCredito.Valor_inicial__c;

        CriarCartaDeCreditoSAPCallout.CorpoDaRequisicao request = new CriarCartaDeCreditoSAPCallout.CorpoDaRequisicao();
        request.CardCode = this.cartaCredito.Conta__r.Id_SAP_txt__c ?? this.cartaCredito.Conta__r.Id_SAP__c;
        request.DocDate = String.valueOf(this.cartaCredito.Data_de_emissao__c);
        request.DocDueDate = String.valueOf(this.cartaCredito.Data_de_validade__c);
        request.DocumentLines = new List<CriarCartaDeCreditoSAPCallout.DocumentoDoCorpoDaRequisicao> { item };

        CriarCartaDeCreditoSAPCallout.CorpoDaRespostaInterface response = this.cartaCreditoSAPCallout.criarCreditNotes(request);
        if (response.obterDocEntry() != null) {
            this.cartaCredito.DocEntry_SAP__c = response.obterDocEntry().toString();
            this.cartaCredito.TransNum_SAP__c = response.obterTransNum().toString();
            this.cartaCredito.Criado_No_SAP__c = true;
        }

        if (this.persistir) this.cartaCreditoRepo.atualizar(this.cartaCredito);
    }

    public Carta_de_Credito__c obterCartaDeCreditoAtualizada() {
        return this.cartaCredito;
    }
}