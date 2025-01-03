/**
 * UseCase utilizada para criar a carta de crédito no SAP com o seu valor inicial. 
 * Autor: Leonardo Barão
 * Data: 30/12/2024
 */
public class CriarCartaDeCreditoSAPUseCase {

    @future(callout=true) 
    public static void executarAsync(Id cartaCreditoId) { new CriarCartaDeCreditoSAP(cartaCreditoId).executar(); }

    public class CriarCartaDeCreditoSAP {
        Carta_de_Credito__c cartaCredito;
        Case casoRelacionado;

        CaseRepository caseRepo;
        CartaDeCreditoRepository cartaCreditoRepo;
        CriarCartaDeCreditoSAPCallout cartaCreditoSAPCallout;

        Log log;

        public CriarCartaDeCreditoSAP(Id cartaCreditoId) {
            this.log = new Log();
            this.caseRepo = new CaseRepository();
            this.cartaCreditoRepo = new CartaDeCreditoRepository();
            this.cartaCreditoSAPCallout = new CriarCartaDeCreditoSAPCallout(this.log);

            this.cartaCredito = this.cartaCreditoRepo.obterPorId(cartaCreditoId);
            this.casoRelacionado = this.caseRepo.obterPorId(this.cartaCredito?.Caso__c);
        }

        public void executar() {
            try {
                if (this.cartaCredito == null) { throw new GenericException('Carta de crédito não encontrada!'); }
                if (this.casoRelacionado == null) { throw new GenericException('Caso relacionado a carta de crédito não encontrado!'); }

                if (origemDaCartaPermitidaParaRealizarIntegracao()) { 
                    criarCartaDeCreditoNoSAP();
                }
            } catch (Exception ex) {
                this.log.excecaoSemSalvar(ex);
            } finally {
                this.log.setContaId(this.cartaCredito?.Conta__c);
                this.log.salvar();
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
                this.cartaCreditoRepo.atualizar(this.cartaCredito);
            }
        }

        private Boolean origemDaCartaPermitidaParaRealizarIntegracao() {
            Set<String> origens = new Set<String> {
                CartaDeCreditoPickListsValues.REDUCAO_DIARIAS
            };

            return origens.contains(this.cartaCredito.Origem__c);
        }
    }
}