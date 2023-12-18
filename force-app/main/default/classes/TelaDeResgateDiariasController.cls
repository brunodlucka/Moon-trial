public without sharing class TelaDeResgateDiariasController {

    @AuraEnabled
    public static Output obterAssinaturasAtivas(String idCaso, Datetime checkin)
    {
        try {            
            Output output = new Output();
            Id contaId = obterIdDaConta(idCaso);
            Date checkinDate = checkin.date();
            List<SBQQ__Subscription__c> listaAssinaturasAtivas = new SubscriptionRepository().obterPorAccountIdECheckIn(contaId, checkinDate);
            //System.debug('lstAssinaturaAtiva: ' + json.serialize(listaAssinaturasAtivas));
            output.converterDa(listaAssinaturasAtivas);
            return output;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
    private static Id obterIdDaConta(String idCaso) {
        if(estaNaComunidade(idCaso)){
            return new UserRepository().obterUsuarioLogado().AccountId;
        }
        return new CaseRepository().obterPorId(idCaso).AccountId;
    }

    private static Boolean estaNaComunidade(String idCaso) {return String.isBlank(idCaso);}

    @AuraEnabled
    public static Integer calcularPontuacaoTarifas(List<QuartoDTO> quartosEscolhidos, Datetime dataCheckIn, Datetime dataCheckOut, String idCaso)
    {
        Integer qtdDias = obterQuantidadeDeDias(dataCheckIn, dataCheckOut);
        Integer pontuacaoQuartos = 0;

        try {
            Map<String, List<Product2>> mapProdutos = mapearProdutos();

            for(QuartoDTO quarto: quartosEscolhidos)
            {
                for(TarifaDTO tarifa: quarto.tarifas)
                {
                    String tipoProduto = 'DUPLO';
                    if(tarifa.classificacao.containsIgnoreCase('Triplo'))
                    {
                        tipoProduto = 'TRIPLO';
                    }

                    pontuacaoQuartos += calcularPontuacao(tarifa, qtdDias, mapProdutos.get(tipoProduto), idCaso, quarto.roomId);
                }
            }

            return pontuacaoQuartos;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    private static Integer calcularPontuacao(TarifaDTO tarifa, Integer qtdDias, List<Product2> lstProduto, String idCaso, String roomId)
    {
        Decimal valorPontuacao = 0;

        Decimal valorMinimoDiario = (tarifa.TotalAfterTax / qtdDias).setScale(2) * tarifa.quantidade;
        for(Product2 produto : lstProduto)
        {
            Decimal valorMaximoProduto = (produto.Valor_Maximo__c * qtdDias).setScale(2);
            if(valorMinimoDiario >= produto.Valor_Minimo__c && valorMinimoDiario <= produto.Valor_Maximo__c)
            {
                valorPontuacao = (valorMaximoProduto*ConfiguracaoEmpresaUtils.fatorPontuacaoMontreal()).setScale(0);
                registrarLogPontuacaoReserva(tarifa, qtdDias, lstProduto, valorMinimoDiario, valorMaximoProduto, Integer.valueOf(valorPontuacao), idCaso, roomId);
                break;
            }
            if ((produto.productCode.equalsIgnoreCase('BLACKTRIPLO')||produto.productCode.equalsIgnoreCase('BLACKDUPLO')) && valorMinimoDiario > produto.Valor_Maximo__c) {
                valorPontuacao = (tarifa.TotalAfterTax*ConfiguracaoEmpresaUtils.fatorPontuacaoMontreal()).setScale(0);
                registrarLogPontuacaoReserva(tarifa, qtdDias, lstProduto, valorMinimoDiario, valorMaximoProduto, Integer.valueOf(valorPontuacao), idCaso, roomId);
            }
        }
        return Integer.valueOf(valorPontuacao);
    }

    private static Map<String,List<Product2>> mapearProdutos()
    {
        List<Product2> listaProdutos = new ProductRepository().obterTodosProdutosValidos();
        Map<String, List<Product2>> mapProdutos = new Map<String, List<Product2>>();
        for(Product2 produto: listaProdutos)
        {
            String productCode = 'TRIPLO';
            if(produto.ProductCode.contains('DUPLO'))
            {
                productCode = 'DUPLO';
            }
            if(mapProdutos.containsKey(productCode))
            {
                mapProdutos.get(productCode).add(produto);
            }else
            {
                mapProdutos.put(productCode,new List<Product2>{produto});
            }
        }
        return mapProdutos;
    }

    private static Integer obterQuantidadeDeDias(DateTime dataHoraEntrada, DateTime dataHoraSaida)
    {
        Date dataEntrada = dateTimeForDate(datahoraEntrada);
        Date dataSaida = dateTimeForDate(datahoraSaida);
        return dataEntrada.daysBetween(dataSaida);
    }

    private static Date dateTimeForDate(Datetime datahora)
    {
        return date.newInstance(datahora.year(), datahora.month(), datahora.day());
    }

    private static void registrarLogPontuacaoReserva(TarifaDTO tarifa, Integer qtdDias, List<Product2> produtosFiltrados, Decimal valorMinimoDiario, Decimal valorMaximoProduto, Integer pontuacao, String idCaso, String roomId) {
        try {
            PontuacaoRequest pontuacaoRequest = new PontuacaoRequest();
            pontuacaoRequest.roomId = roomId;
            pontuacaoRequest.tarifa = tarifa;
            pontuacaoRequest.qtdDias = qtdDias;
            pontuacaoRequest.produtosFiltrados = produtosFiltrados;
            pontuacaoRequest.valorMinimoDiario = valorMinimoDiario;
            pontuacaoRequest.valorMaximoProduto = valorMaximoProduto;

            new Log().adicionaLog(LogTipo.PONTUACAO_RESERVA_OMNIBEES, JSON.serializePretty(pontuacaoRequest), String.valueOf(pontuacao), idCaso, obterIdDaConta(idCaso));
        } catch (Exception ex) {
            new Log().excecao(ex);
        }
    }

    public class Output {
        @AuraEnabled public List<AssinaturaDTO> listaAssinaturas {get; set;}

        public Output()
        {
            this.listaAssinaturas = new List<AssinaturaDTO>();
        }

        public void converterDa(List<SBQQ__Subscription__c> assinaturasAtivas) {

            for (SBQQ__Subscription__c assinatura : assinaturasAtivas) {
                if(assinatura.SBQQ__CoveredAssets__r.size() == 0) {
                    continue;
                }
                AssinaturaDTO assinaturaDTO = new AssinaturaDTO();
                assinaturaDTO.nomeAssinatura = assinatura.Name;
                assinaturaDTO.nomeProduto = assinatura.SBQQ__ProductName__c;
                assinaturaDTO.diariasDisponiveis = assinatura.SBQQ__CoveredAssets__r.size();
                assinaturaDTO.diariasSelecionadas = 0;
                assinaturaDTO.dataInicial = assinatura.SBQQ__StartDate__c.format();
                assinaturaDTO.dataFinal = assinatura.SBQQ__EndDate__c.format();
                assinaturaDTO.pontosEquivalentes = Integer.valueOf(assinatura.SBQQ__Product__r.Pontos_Omnibees__c);
                assinaturaDTO.pontosEquivalentesPorAssinatura = 0;
                assinaturaDTO.Id = assinatura.Id;
                assinaturaDTO.idBotaoSomar = assinaturaDTO.Id+'idBotaoSomar';
                assinaturaDTO.idBotaoDiminuir = assinaturaDTO.Id+'idBotaoDiminuir';
                assinaturaDTO.totalDiariasNecessarias = 0;

                this.listaAssinaturas.add(assinaturaDTO);
            }
        }
    }

    public class AssinaturaDTO {
        @AuraEnabled public String id {get; set;}
        @AuraEnabled public String nomeAssinatura {get; set;}
        @AuraEnabled public String nomeProduto {get; set;}
        @AuraEnabled public Integer diariasDisponiveis {get; set;}
        @AuraEnabled public Integer diariasSelecionadas {get; set;}
        @AuraEnabled public String dataInicial {get; set;}
        @AuraEnabled public String dataFinal {get; set;}
        @AuraEnabled public Integer pontosEquivalentes {get; set;}
        @AuraEnabled public Integer pontosEquivalentesPorAssinatura {get; set;}
        @AuraEnabled public String idBotaoSomar {get; set;}
        @AuraEnabled public String idBotaoDiminuir {get; set;}
        @AuraEnabled public Integer totalDiariasNecessarias {get; set;}

    }

    public class QuartoDTO
    {
        @AuraEnabled public String roomId {get; set;}
        @AuraEnabled public List<TarifaDTO> tarifas {get; set;}
    }

    public class TarifaDTO
    {
        @AuraEnabled public Integer quantidade {get; set;}
        @AuraEnabled public String classificacao {get; set;}
        @AuraEnabled public Decimal TotalAfterTax {get; set;}
        @AuraEnabled public String ratePlanId {get; set;}
    }

    public class PontuacaoRequest {
        String roomId { get; set; }
        TarifaDTO tarifa { get; set; }
        Integer qtdDias { get; set; }
        Decimal valorMinimoDiario { get; set; }
        Decimal valorMaximoProduto { get; set; }
        List<Product2> produtosFiltrados { get; set; }
    }
}