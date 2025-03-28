/**
 * UseCase utilizada para criar uma nota fiscal de entrada no SAP.
 * Os itens da NE devem ser itens de manutenção de valor pago.
 * A responsabilidade dessa classe é:
 * 1 - Verificar/criar o cliente relacionado previamente como fornecedor.
 * 2 - Criar a NE (PurchaseInvoices) utilizando a mesma estrutura da Invoice (ParcelaSAPCallout.Parcela).
 * 3 - Armazenar o IDSAPFornecedorTxt na conta e os identificadores de documento do SAP na carta de crédito.
 * Autor: Leonardo Barão
 * Data: 14/03/2025
 */
public class CriarNotaFiscalEntradaSAPUseCase {
    Account conta;
    Carta_de_Credito__c cartaDeCredito;
    List<Item_de_manutencao__c> itensValoresPagos;

    Log log;
    TokenSAP token;

    ClienteSAPCallout clienteSAPCallout;
    ParcelaSAPCallout parcelaSAPCallout;

    public CriarNotaFiscalEntradaSAPUseCase(Account conta, Carta_de_Credito__c cartaDeCredito, List<Item_de_manutencao__c> itensValoresPagos, Log log, TokenSAP token) {
        this.conta = conta;
        this.cartaDeCredito = cartaDeCredito;
        this.itensValoresPagos = itensValoresPagos;
        this.log = log;
        this.token = token;

        this.clienteSAPCallout = new ClienteSAPCallout(this.log, this.token);
        this.parcelaSAPCallout = new ParcelaSAPCallout(this.log, this.token);
    }

    public void executar() {
        try {
            persisteClienteFornecedor();
            criarNotaFiscalDeEntrada();
        } catch (Exception ex) {
            System.debug('Exception CriarNotaFiscalDeEntradaSAPUseCase >>> ' + ex.getMessage());
            System.debug(ex.getStackTraceString());
            
            this.log.excecaoSemSalvar(ex);
        }
    }

    private void persisteClienteFornecedor() {
        String documento = this.conta.Numero_do_Documento_2__c;
        ClienteSAPCallout.Customer clienteFornecedor = this.clienteSAPCallout.consultar(documento);

        if (String.isNotEmpty(clienteFornecedor?.CardCode) && String.isEmpty(this.conta.IDSAPFornecedorTxt__c)) {
            this.conta.IDSAPFornecedorTxt__c = clienteFornecedor.CardCode;
        } else {
            Boolean fornecedorCriado = this.clienteSAPCallout.cadastrar(this.conta, true);
            if (fornecedorCriado) {
                this.conta.IDSAPFornecedorTxt__c = this.conta.IDSAPFornecedor__c;    
            }
        }
    }

    private void criarNotaFiscalDeEntrada() {
        if (this.cartaDeCredito?.Id == null) throw new GenericException('Não possui carta de crédito para vincular NE criada');
        if (String.isEmpty(this.conta?.IDSAPFornecedorTxt__c)) throw new GenericException('Não ID de fornecedor no SAP para informar na criação da NE');

        ParcelaSAPCallout.Parcela respostaNE = this.parcelaSAPCallout.criarNotaFiscalDeEntrada(montarPayloadNE());
        if (respostaNE.criada()) {
            this.cartaDeCredito.DocEntry_SAP__c = respostaNE.DocEntry;
            this.cartaDeCredito.TransNum_SAP__c = respostaNE.TransNum;
        }
    }

    private ParcelaSAPCallout.Parcela montarPayloadNE() {
        ParametrosSAP__mdt usagesSAP = ParametrosSAP__mdt.getInstance('Usage');
        ParametrosSAP__mdt codeSAP = ParametrosSAP__mdt.getInstance('Code');

        ParcelaSAPCallout.Parcela cabecalhoNE = new ParcelaSAPCallout.Parcela();
        cabecalhoNE.CardCode = this.conta.IDSAPFornecedorTxt__c;
        cabecalhoNE.DocDate = String.valueOf(Date.today());
        cabecalhoNE.DocDueDate = String.valueOf(Date.today());
        cabecalhoNE.JournalMemo = 'NE - Valor pago - Cancelamento de assinaturas';
        cabecalhoNE.Comments = '';

        List<ParcelaSAPCallout.ItemParcela> itensNE = new List<ParcelaSAPCallout.ItemParcela>();
        for (Item_de_manutencao__c imValorPago : this.itensValoresPagos) {
            if (String.isEmpty(cabecalhoNE.Comments)) {
                cabecalhoNE.Comments = imValorPago.Assinatura__r.Name;
            } else {
                cabecalhoNE.Comments += '\r';
                cabecalhoNE.Comments += imValorPago.Assinatura__r.Name;
            }

            ParcelaSAPCallout.ItemParcela itemParc = new ParcelaSAPCallout.ItemParcela();
            itemParc.Usage = usagesSAP.NotaDeEntradaCartaDeCredito__c.intValue().toString();
            itemParc.ItemCode = codeSAP.NotaDeEntradaItemCode__c;
            itemParc.TaxCode = codeSAP.NotaDeEntradaTaxCode__c;
            itemParc.UnitPrice = imValorPago.ValorTotal__c;
            itemParc.CostingCode = imValorPago.Assinatura__r.SBQQ__Product__r.Control_Account__c.toString();
            itemParc.Quantity = 1;
            itensNE.add(itemParc);
        }   

        cabecalhoNE.DocumentLines = itensNE;
        return cabecalhoNE;
    }
}