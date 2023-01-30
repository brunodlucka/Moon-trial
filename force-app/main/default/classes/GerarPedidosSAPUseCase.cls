public class GerarPedidosSAPUseCase {

    List<Resgate__c> newRecordList;
    Map<Id, Resgate__c> oldRecordMap;

    public static final String COSTING_CODE_VENDA = '11212200';
    public static final String COSTING_CODE_COMPRA = '11212500';
    public static final String CONVERSAO = 'Conversão';
    public static final String RESSARCIMENTO = 'Ressarcimento de hotel não conveniado';
    public static final String USAGE_VENDA = '16';
    public static final String USAGE_COMPRA = '40';
    public static final String USAGE_VENDA_RESERVA = '39';
    public static final String USAGE_COMPRA_RESERVA = '36';
    public static final String UM = '1';
    public static final String DOC_TYPE = 'I';
    public static final String NUM_AT_CARD = 'Conversão de diárias da Assinatura Nº';
    public static final String NUM_AT_CARD_RESSARCIMENTO = 'Ressarcimento de hotel não coveniado. Resgate SF Nº';

    public GerarPedidosSAPUseCase(List<Resgate__c> newRecordList, Map<Id, Resgate__c> oldRecordMap) {
        this.newRecordList = newRecordList;
        this.oldRecordMap = oldRecordMap;
    }

    public void executar() {
        List<Resgate__c> resgates = new List<Resgate__c>();

        for(Resgate__c resgate : this.newRecordList) {
            if(concluiuResgate(resgate, this.oldRecordMap)) {
                resgates.add(resgate);
            }
        }

        if(!resgates.isEmpty()) {
            System.enqueueJob(new GerarPedidosSAP(resgates));
        }
    }

    private Boolean concluiuResgate(Resgate__c resgate, Map<Id, Resgate__c> oldRecordMap) {
        return oldRecordMap.get(resgate.Id).Status__c != ResgatePickListsValues.CONCLUIDO &&
            resgate.Status__c == ResgatePickListsValues.CONCLUIDO &&
            (resgate.RecordTypeId == ConfiguracaoEmpresaUtils.CONVERSAO_RT || 
            resgate.RecordTypeId == ConfiguracaoEmpresaUtils.RESSARCIMENTO_RT);
    }


    public class GerarPedidosSAP implements Queueable, Database.AllowsCallouts {
        List<Resgate__c> resgates;
        private ResgateRepository resgateRepo;
        private SubscriptionRepository subscriptionRepo;
        private AssetRepository assetRepo;
        private Map<Id, List<Asset>> diariasUtilizadasPorResgateMap;
        private Map<Id, List<Item_de_resgate__c>> itensPorResgateMap;
        private Map<Id, SBQQ__Subscription__c> assinaturasPorIdMap;
        private List<Asset> diariasUtilizadas;
        private List<Item_de_resgate__c> itensDeResgate;
        private PedidoSAPCallout pedidoSAPCallout;
        private Log log;
        private ItemdeResgateRepository itemResgateRepo;
        List<Resgate__c> resgatesAAtualizar;

        public GerarPedidosSAP(List<Resgate__c> resgates) {
            this.log = new Log();
            this.resgates = resgates;
            this.itemResgateRepo = new ItemdeResgateRepository();
            this.resgateRepo = new ResgateRepository();
            this.assetRepo = new AssetRepository();
            this.subscriptionRepo = new SubscriptionRepository();
            this.pedidoSAPCallout = new PedidoSAPCallout(log);
            this.resgatesAAtualizar = new List<Resgate__c>();
        }

        public void execute(QueueableContext context) {
            Resgate__c resgateDaIteracao;
            try {
                this.diariasUtilizadas = this.assetRepo.obterPorResgates(getResgatesIds(), new List<String>{AssetPickListsValues.CONVERTIDO});
                System.debug('JJ:' + JSON.serialize(this.diariasUtilizadas));
                this.diariasUtilizadasPorResgateMap = obterDiariasUtilizadasPorResgate();
                this.itensDeResgate = this.itemResgateRepo.obterPorResgates(getResgatesIds());
                this.itensPorResgateMap = obterItensPorResgate();
                System.debug('JJ2:' + JSON.serialize(this.diariasUtilizadasPorResgateMap));
                this.assinaturasPorIdMap = new Map<Id, SBQQ__Subscription__c>(this.subscriptionRepo.obterPorId(getAssinaturasIds()));
				System.debug('RESGATES' + this.resgates.size());
                for(Resgate__c resgate : this.resgates) {
                    resgateDaIteracao = resgate;
                    gerarPedidosDo(resgate);
                }
                this.log.salvar();
                if(!this.resgatesAAtualizar.isEmpty()) {
                    this.resgateRepo.atualizar(this.resgatesAAtualizar);
                }

            } catch (Exception ex) {
                new Log().excecao(ex, resgateDaIteracao);
            }
        }

        private void gerarPedidosDo(Resgate__c resgate) {
            List<Asset> diariasUtilizadas = this.diariasUtilizadasPorResgateMap.get(resgate.Id);

            Map<Id, List<Asset>> diariasUtilizadasPorAssinaturaMap = obterDiariasUtilizadasPorAssinatura(diariasUtilizadas);
            Boolean criouTodosOsPedidos = true;

            for(Id assinaturaId : diariasUtilizadasPorAssinaturaMap.KeySet()) {

                SBQQ__Subscription__c assinatura = assinaturasPorIdMap.get(assinaturaId);
                Integer totalDiarias = diariasUtilizadasPorAssinaturaMap.get(assinaturaId).size();

                if(isRessarcimento(resgate)) {
                    PedidoSAPCallout.Pedido pedido = this.pedidoSAPCallout.criarPedidoVenda(montarPedidoDeVendaRessarcimento(assinatura, diariasUtilizadas, resgate));
                    System.debug('pedido Ressarcido ' + pedido);
                    if(!pedido.pedidoCriado()) {
                        criouTodosOsPedidos = false;
                        break;
                    }
                } else{
                    PedidoSAPCallout.Pedido pedido = this.pedidoSAPCallout.criarPedidoVenda(montarPedidoDeVenda(assinatura, totalDiarias, resgate));
                    if(!pedido.pedidoCriado()) {
                        criouTodosOsPedidos = false;
                        break;
                    }
                }

                this.log.setResgateId(resgate.Id);

                // if(!pedido.pedidoCriado()) {
                //     criouTodosOsPedidos = false;
                //     break;
                // }

                if(isRessarcimento(resgate)) {
                    PedidoSAPCallout.Pedido pedido = this.pedidoSAPCallout.criarPedidoCompra(montarPedidoCompraRessarcimento(assinatura, resgate, diariasUtilizadas));

                    if(!pedido.pedidoCriado()) {
                        criouTodosOsPedidos = false;
                        break;
                    }
                } else {
                    PedidoSAPCallout.Pedido pedido = this.pedidoSAPCallout.criarPedidoCompra(montarPedidoDeCompra(assinatura, totalDiarias, resgate));

                    if(!pedido.pedidoCriado()) {
                        criouTodosOsPedidos = false;
                        break;
                    }
                }

                this.log.setResgateId(resgate.Id);

                // if(!pedido.pedidoCriado()) {
                //     criouTodosOsPedidos = false;
                //     break;
                // }
            }

            if(criouTodosOsPedidos) {
                Resgate__c resgateAAtualizar = new Resgate__c(Id = resgate.Id);
                resgateAAtualizar.CriadoNoSAP__c = true;
                this.resgatesAAtualizar.add(resgateAAtualizar);
            }
        }

        private PedidoSAPCallout.Pedido montarPedidoDeVenda(SBQQ__Subscription__c assinatura, Integer totalDiarias, Resgate__c resgate) {
            PedidoSAPCallout.Pedido pedido = new PedidoSAPCallout.Pedido();
            System.debug('assinatura.SBQQ__Account__r.Id_SAP__c ' + assinatura.SBQQ__Account__r.Id_SAP__c);
            System.debug('assinatura.SBQQ__Contract__r.ContractNumber ' + assinatura.SBQQ__Contract__r.ContractNumber);
            pedido.CardCode = assinatura.SBQQ__Account__r.Id_SAP__c;
            String numeroDoContrato = assinatura.SBQQ__Contract__r.ContractNumber;
            String sequenceSerial = numeroDoContrato.contains('CF') ? numeroDoContrato.substringAfter('CF') : numeroDoContrato;
            pedido.SequenceSerial = sequenceSerial;

            PedidoSAPCallout.ItemPedido item = new PedidoSAPCallout.ItemPedido();
            item.Usage = USAGE_VENDA;
            item.Quantity = totalDiarias;
            item.UnitPrice = assinatura.SBQQ__ListPrice__c;
            item.LineTotal = item.UnitPrice * item.Quantity;
            item.CostingCode = COSTING_CODE_VENDA;
            item.AgreementNo = assinatura.SBQQ__Contract__r.ID_Assinatura_SAP__c;
            item.AgreementRowNumber = UM;

            return montarPedido(assinatura, resgate, pedido, item);
        }

        private PedidoSAPCallout.Pedido montarPedido(SBQQ__Subscription__c assinatura, Resgate__c resgate, PedidoSAPCallout.Pedido pedido, PedidoSAPCallout.ItemPedido item) {
            pedido.DocDueDate = String.valueOf(Date.today());
            pedido.DocDate = String.valueOf(Date.today());
            pedido.NumAtCard = NUM_AT_CARD + assinatura.Name.substringAfter('SUB-');
            pedido.BPL_IDAssignedToInvoice = UM;
            pedido.DocType = DOC_TYPE;
            pedido.ControlAccount = String.valueOf(assinatura.SBQQ__Product__r.Control_Account__c);

            item.ItemCode = assinatura.SBQQ__Product__r.IdSAP__c;
            item.U_ConvertionId = resgate.IdSAP__c;
            item.U_Category = assinatura.SBQQ__Product__r.Name;
            item.U_TypeId = UM;

            pedido.DocumentLines = new List<PedidoSAPCallout.ItemPedido>{item};
            return pedido;
        }

        private PedidoSAPCallout.Pedido montarPedidoDeCompra(SBQQ__Subscription__c assinatura, Integer totalDiarias, Resgate__c resgate) {
            PedidoSAPCallout.Pedido pedido = new PedidoSAPCallout.Pedido();
            pedido.CardCode = ConfiguracaoEmpresaUtils.obterCodigoParceiroPedidoCompra();

            PedidoSAPCallout.ItemPedido item = new PedidoSAPCallout.ItemPedido();
            item.Quantity = 1;
            item.FreeText = CONVERSAO;
            item.Usage = USAGE_COMPRA;
            item.UnitPrice = valorUnitarioDiaria(assinatura, totalDiarias);
            item.LineTotal = valorUnitarioDiaria(assinatura, totalDiarias);
            item.CostingCode = COSTING_CODE_COMPRA;

            return montarPedido(assinatura, resgate, pedido, item);
        }

        private PedidoSAPCallout.Pedido montarPedidoDeVendaRessarcimento(SBQQ__Subscription__c assinatura, List<Asset> diariasUtilizadas, Resgate__c resgate) {
            Integer AgreementRowNumber = 1;
            PedidoSAPCallout.Pedido pedido = new PedidoSAPCallout.Pedido();
            List<PedidoSAPCallout.ItemPedido> itens = new List<PedidoSAPCallout.ItemPedido>();
            pedido.CardCode = assinatura.SBQQ__Account__r.Id_SAP__c;
            pedido.SequenceSerial = assinatura.SBQQ__Contract__r.ContractNumber.substringAfter('CF');
    
            for(Asset ativo : diariasUtilizadas) {
                PedidoSAPCallout.ItemPedido item = new PedidoSAPCallout.ItemPedido();
                item.ItemCode = assinatura.SBQQ__Product__r.IdSAP__c;
                item.Quantity = 1;
                item.UnitPrice = assinatura.SBQQ__ListPrice__c;
                item.LineTotal = item.UnitPrice;
                item.AgreementNo = assinatura.SBQQ__Contract__r.ID_Assinatura_SAP__c;
                item.Usage = USAGE_VENDA_RESERVA;
                item.U_BookingId = resgate.Name.substringAfter('RGT-');
                item.U_Category = assinatura.SBQQ__Product__r.Name;
                item.CostingCode = COSTING_CODE_VENDA;
                item.U_TypeId = UM;
                item.AgreementRowNumber = String.valueOf(AgreementRowNumber);
                itens.add(item);
                AgreementRowNumber = 1;
            }

            return montarPedidoRessarcimento(assinatura, resgate, pedido, itens);
        }

        private PedidoSAPCallout.Pedido montarPedidoRessarcimento(SBQQ__Subscription__c assinatura, Resgate__c resgate, PedidoSAPCallout.Pedido pedido, List<PedidoSAPCallout.ItemPedido> itens) {
            List<Item_de_resgate__c> itesDoResgate = itensPorResgateMap.get(resgate.id);
            pedido.DocDueDate = String.valueOf(itesDoResgate[0].Check_out__c); 
            pedido.DocDate = String.valueOf(itesDoResgate[0].Check_in__c); 
            pedido.NumAtCard = NUM_AT_CARD_RESSARCIMENTO + resgate.Name.substringAfter('RGT-');
            pedido.BPL_IDAssignedToInvoice = UM;
            pedido.DocType = DOC_TYPE;
            pedido.ControlAccount = String.valueOf(assinatura.SBQQ__Product__r.Control_Account__c);
    
            pedido.DocumentLines = itens;
            return pedido;
        }

        private PedidoSAPCallout.Pedido montarPedidoCompraRessarcimento(SBQQ__Subscription__c assinatura, Resgate__c resgate,  List<Asset> diariasUtilizadas) {

            Integer AgreementRowNumber = 1;

            PedidoSAPCallout.Pedido pedido = new PedidoSAPCallout.Pedido();
            List<PedidoSAPCallout.ItemPedido> itens = new List<PedidoSAPCallout.ItemPedido>();
            pedido.CardCode = ConfiguracaoEmpresaUtils.obterCodigoParaHotelNaoConveniado(); 

            for (Asset ativo : diariasUtilizadas) {
                PedidoSAPCallout.ItemPedido item = new PedidoSAPCallout.ItemPedido();
                item.ItemCode = assinatura.SBQQ__Product__r.IdSAP__c;
                item.Quantity = 1;
                item.FreeText = RESSARCIMENTO;
                item.Usage = USAGE_COMPRA_RESERVA;
                //tem.AgreementRowNumber = String.valueOf(AgreementRowNumber);
                item.U_BookingId = resgate.Name.substringAfter('RGT-');
                item.U_Category = assinatura.SBQQ__Product__r.Categoria_SAP__c;
                item.UnitPrice = valorUnitarioDiariaReembolso(resgate, diariasUtilizadas.size());
                item.LineTotal = item.UnitPrice;
                item.CostingCode = COSTING_CODE_VENDA;
                item.U_TypeId = UM;
                itens.add(item);
                AgreementRowNumber += 1;
            }

            return montarPedidoRessarcimento(assinatura, resgate, pedido, itens);
        }

        private Decimal valorUnitarioDiariaReembolso(Resgate__c resgate, Integer totalDiarias) {return resgate.Valor_de_reembolso__c * totalDiarias;}


        private Decimal valorUnitarioDiaria(SBQQ__Subscription__c assinatura, Integer totalDiarias) {return assinatura.SBQQ__Product__r.Valor_Maximo__c * totalDiarias;}

        private List<Id> getResgatesIds() {
            List<Id> resgatesIds = new List<Id>();
            for(Resgate__c resgate : this.resgates) {
                resgatesIds.add(resgate.Id);
            }
            return resgatesIds;
        }

        private Set<Id> getAssinaturasIds() {
            Set<Id> assinaturasIds = new Set<Id>();
            for(Asset diaria : this.diariasUtilizadas) {
                assinaturasIds.add(diaria.SBQQ__CurrentSubscription__c);
            }
            return assinaturasIds;
        }

        private Map<Id, List<Asset>> obterDiariasUtilizadasPorResgate() {
            Map<Id, List<Asset>> diariasUtilizadasPorResgateMap = new Map<Id, List<Asset>>();
            for(Asset diaria : this.diariasUtilizadas) {
                if(diariasUtilizadasPorResgateMap.containsKey(diaria.Resgate__c)) {
                    diariasUtilizadasPorResgateMap.get(diaria.Resgate__c).add(diaria);
                } else {
                    diariasUtilizadasPorResgateMap.put(diaria.Resgate__c, new List<Asset>{diaria});
                }
            }
            return diariasUtilizadasPorResgateMap;
        }

        private Map<Id, List<Item_de_resgate__c>> obterItensPorResgate() {
            Map<Id, List<Item_de_resgate__c>> itensPorResgateMap = new Map<Id, List<Item_de_resgate__c>>();
            for(Item_de_resgate__c item : this.itensDeResgate) {
                if(itensPorResgateMap.containsKey(item.Resgate__c)) {
                    itensPorResgateMap.get(item.Resgate__c).add(item);
                } else {
                    itensPorResgateMap.put(item.Resgate__c, new List<Item_de_resgate__c>{item});
                }
            }
            return itensPorResgateMap;
        }

        private Map<Id, List<Asset>> obterDiariasUtilizadasPorAssinatura(List<Asset> diariasUtilizadas) {
            Map<Id, List<Asset>> diariasUtilizadasPorAssinaturaMap = new Map<Id, List<Asset>>();
            for(Asset diaria : diariasUtilizadas) {
                if(diariasUtilizadasPorAssinaturaMap.containsKey(diaria.SBQQ__CurrentSubscription__c)) {
                    diariasUtilizadasPorAssinaturaMap.get(diaria.SBQQ__CurrentSubscription__c).add(diaria);
                } else {
                    diariasUtilizadasPorAssinaturaMap.put(diaria.SBQQ__CurrentSubscription__c, new List<Asset>{diaria});
                }
            }
            return diariasUtilizadasPorAssinaturaMap;
        }

        private Boolean isRessarcimento(Resgate__c resgate) {
            return resgate.RecordTypeId == ConfiguracaoEmpresaUtils.RESSARCIMENTO_RT;
        }
    }
}