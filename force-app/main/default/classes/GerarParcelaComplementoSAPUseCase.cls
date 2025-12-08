/**
 * UseCase utilizada para criar parcela no SAP referente ao complemento de reserva. [8086]
 * Essa UseCase realiza a integração com o SAP e o retorno bem-sucedido é gravado no big object ComplementoSAP__b.
 * Autor: Leonardo Barão
 * Data: 02/09/2024
 */
public class GerarParcelaComplementoSAPUseCase {

    @future(callout=true) 
    public static void executarAsync(Id resgateId) {
        new GerarParcelaComplementoSAP(resgateId).executar();
    }

    public class GerarParcelaComplementoSAP {
        ParametrosSAP__mdt codeSAP = ParametrosSAP__mdt.getInstance('Code');
        ParametrosSAP__mdt usageSAP = ParametrosSAP__mdt.getInstance('Usage');

        Resgate__c resgate;
        Log log;
        TokenSAP tokenSAP;
    
        ParcelaSAPCallout parcelaSAPCallout;
        ProductRepository productRepo;

        public GerarParcelaComplementoSAP(Id resgateId) {
            this.resgate = new ResgateRepository().obterPorId(resgateId);
            this.log = new Log();
            this.tokenSAP = new TokenSAP(this.log);
            this.parcelaSAPCallout = new ParcelaSAPCallout(this.log, this.tokenSAP);
            this.productRepo = new ProductRepository();
        }

        public void executar() {
            try {
                Boolean precisaCriarParcela = ComplementoSAPController.precisaCriarRegistroComplementoSAP(this.resgate.Id, TipoDocumentoSAPPickListValues.PARCELA);
                
                if (precisaCriarParcela) criarParcelaComplementoSAP();
            } catch (Exception ex) {
                this.log.excecaoSemSalvar(ex);
            } finally {
                this.log.setContaId(this.resgate?.Conta__c);
                this.log.setResgateId(this.resgate.Id);
                this.log.salvar();
            }
        }
    
        private void criarParcelaComplementoSAP() {
            ParcelaSAPCallout.Parcela parcelaResponse = this.parcelaSAPCallout.criarParcela(montarParcelaComplemento());
    
            if (parcelaResponse.criada()) {
                inserirRetornoParcelaComplementoSAP(parcelaResponse);
                atualizarResgate(parcelaResponse);
            }
        }

        private void atualizarResgate(ParcelaSAPCallout.Parcela parcela) {
            Resgate__c resgate = new Resgate__c(
                Id = this.resgate.Id,
                DocEntryParcelaoComplemento__c = parcela.DocEntry
            );
            update resgate;
        }
    
        private ParcelaSAPCallout.Parcela montarParcelaComplemento() {
            String produtoDinamico = this.resgate.QuantidadeParcelasComplemento__c > 0 ? 'COMPLEMENTO_RESERVA' : 'COMPLEMENTO_BONIFICADO';
            Product2 produtoComplemento = this.productRepo.obterPorProductCode(produtoDinamico);
            
            String usageComplementoBonificado = String.valueOf(usageSAP.UsageComplementoBonificado__c.intValue());
            String usageComplementoReserva = String.valueOf(usageSAP.UsageComplementoReserva__c.intValue());
            
            ParcelaSAPCallout.Parcela parcela = new ParcelaSAPCallout.Parcela();
            parcela.CardCode = this.resgate.Conta__r.Id_SAP_txt__c ?? this.resgate.Conta__r.Id_SAP__c;
            parcela.DocDate = this.resgate.CreatedDate.format('yyyy-MM-dd');
            parcela.DocDueDate = this.resgate.Check_out__c.format('yyyy-MM-dd');        
            parcela.SequenceSerial = this.resgate.Conta__r.Id_Assinatura_Vindi__c;
            parcela.Comments = montarComentario(this.resgate.Numero_da_reserva__c);
            parcela.NumAtCard = this.resgate.Name;
            parcela.ControlAccount = formatarControlAccount(String.valueOf(produtoComplemento.Control_Account__c));
            parcela.U_Mon_Resgate = this.resgate.Name;

            ParcelaSAPCallout.Tax taxExtension = new ParcelaSAPCallout.Tax();
            taxExtension.MainUsage = produtoDinamico == 'COMPLEMENTO_RESERVA' ? usageComplementoReserva : usageComplementoBonificado;
            parcela.TaxExtension = taxExtension;
    
            ParcelaSAPCallout.ItemParcela item = new ParcelaSAPCallout.ItemParcela();
            item.ItemCode = produtoComplemento.IdSAP__c;
            item.Usage = produtoDinamico == 'COMPLEMENTO_RESERVA' ? usageComplementoReserva : usageComplementoBonificado;
            item.U_TypeId = '1';
            item.CostingCode = codeSAP.VendaCostingCode__c;
            item.Quantity = 1;
            item.UnitPrice = this.resgate.ValorComplemento__c;
            item.CostingCode2 = produtoComplemento.Categoria_SAP__c;
            
            parcela.DocumentLines = new List<ParcelaSAPCallout.ItemParcela> { item };
            
            return parcela;
        }

        private String formatarControlAccount(String controlAccount){

            String controlAccountFormatada;
    
            if (controlAccount != null && controlAccount.length() >= 9) {
                String parte1 = controlAccount.substring(0, 1);
                String parte2 = controlAccount.substring(1, 3);
                String parte3 = controlAccount.substring(3, 5);
                String parte4 = controlAccount.substring(5, 7);
                String parte5 = controlAccount.substring(7, 9);
                
                controlAccountFormatada = parte1 + '.' + parte2 + '.' + parte3 + '.' + parte4 + '.' + parte5;
            }
    
            return controlAccountFormatada;
        }
    
        private String montarComentario(String numeroReserva) {
            return String.format('Complemento gerado para reserva {0}', new List<String> { numeroReserva });
        }
    
        private void inserirRetornoParcelaComplementoSAP(ParcelaSAPCallout.Parcela parcela) {
            ComplementoSAP__b itemDoc = new ComplementoSAP__b(
                Resgate__c = this.resgate.Id,
                TipoDocumento__c = TipoDocumentoSAPPickListValues.PARCELA,
                DocEntry__c = parcela.DocEntry,
                DocNum__c = parcela.DocNum,
                TransNum__c = parcela.TransNum
            );
            
            if (!Test.isRunningTest()) Database.insertImmediate(itemDoc);
        }        
    }
}