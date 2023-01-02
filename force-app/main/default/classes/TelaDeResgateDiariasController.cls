public without sharing class TelaDeResgateDiariasController {

    // @AuraEnabled
    // public static Output obterAssinaturasAtivas(String Id) {
    //     try {
    //         Output output = new Output();
    //         User usuarioLogado = new UserRepository().obterUsuarioLogado();
    //         System.debug('usuarioLogado ' + usuarioLogado);
    //         System.debug('casoId ' + Id);
    //         if(usuarioLogado == null) {
    //             throw new GenericException('Não possui Conta vinculada!');
    //         }
	// 		System.debug('usuarioLogado.AccountId '+usuarioLogado.AccountId);
    //         Account conta; 
    //         conta = new AccountRepository().obterPorId(usuarioLogado.AccountId);

    //         if(conta == null) 
    //         {
    //             Case caso = new CaseRepository().obterPorId(Id);
    //             System.debug('caso.AccountId '+caso.AccountId);
    //             conta = new AccountRepository().obterPorId(caso.AccountId);
    //         }
    //         System.debug('contaPorCaso.id '+conta.id);
            
    //         List<SBQQ__Subscription__c> listaAssinaturasAtivas = new SubscriptionRepository().obterPorAccountId(conta.Id);

    //         output.converterDa(listaAssinaturasAtivas);
	// 		System.debug('==== output'+output);
    //         return output;

    //     } catch (Exception e) {
    //         System.debug('Exception : ' + e.getMessage() + ' - ' + e.getStackTraceString());
    //         throw new AuraHandledException(e.getMessage());
    //     }
    // }

    //US 2432396 - Daniel Fehnle - 23/09/2022 
    @AuraEnabled
    public static Output obterAssinaturasAtivas(String idCaso) 
    {
        try {
            Output output = new Output();
            Id contaId = obterIdDaConta(idCaso);
           
            List<SBQQ__Subscription__c> listaAssinaturasAtivas = new SubscriptionRepository().obterPorAccountId(contaId);

            output.converterDa(listaAssinaturasAtivas);
			System.debug('==== output'+output);
            return output;

        } catch (Exception e) {
            System.debug('Exception : ' + e.getMessage() + ' - ' + e.getStackTraceString());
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
    
    //US 2432396 - Daniel Fehnle - 23/09/2022 
    @AuraEnabled
    public static Integer calcularPontuacaoTarifas(List<QuartoDTO> quartosEscolhidos, Datetime dataCheckIn, Datetime dataCheckOut) 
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
                    pontuacaoQuartos += calcularPontuacao(tarifa, qtdDias, mapProdutos.get(tipoProduto));
                }
            }

            return pontuacaoQuartos;

        } catch (Exception e) {
            System.debug('Exception : ' + e.getMessage() + ' - ' + e.getStackTraceString());
            throw new AuraHandledException(e.getMessage());
        }
    }

    private static Integer calcularPontuacao(TarifaDTO tarifa, Integer qtdDias, List<Product2> lstProduto) 
    {
        Decimal valorPontuacao = 0;

        Decimal valorMinimoDiario = (tarifa.TotalAfterTax / qtdDias).setScale(2) * tarifa.quantidade;
        System.debug('>>>>>>>>> valorMinimoDiario ' + valorMinimoDiario);

        for(Product2 produto : lstProduto) 
        {
            Decimal valorMaximoProduto = (produto.Valor_Maximo__c * qtdDias).setScale(2);
            System.debug('>>>>>>>>> valorMaximoProduto ' + valorMaximoProduto);
            System.debug('>>>>>>>>> produto.Valor_Minimo__c ' + produto.Valor_Minimo__c);
            System.debug('>>>>>>>>> produto.Valor_Maximo__c ' + produto.Valor_Maximo__c);
            System.debug('>>>>>>>>> valorMinimoDiario >= produto.Valor_Minimo__c ' + (valorMinimoDiario >= produto.Valor_Minimo__c));
            System.debug('>>>>>>>>> valorMinimoDiario <= produto.Valor_Maximo__c ' + (valorMinimoDiario <= produto.Valor_Maximo__c));

            if(valorMinimoDiario >= produto.Valor_Minimo__c && valorMinimoDiario <= produto.Valor_Maximo__c) 
            {
                valorPontuacao = (valorMaximoProduto*ConfiguracaoEmpresaUtils.fatorPontuacaoMontreal()).setScale(0);
                break;        
            }
            if ((produto.productCode.equalsIgnoreCase('BLACKTRIPLO')||produto.productCode.equalsIgnoreCase('BLACKDUPLO')) && valorMinimoDiario > produto.Valor_Maximo__c) {
                valorPontuacao = (tarifa.TotalAfterTax*ConfiguracaoEmpresaUtils.fatorPontuacaoMontreal()).setScale(0);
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
    //Fim US 2432396 - Daniel Fehnle - 23/09/2022 

    public class Output {
        @AuraEnabled public List<AssinaturaDTO> listaAssinaturas {get; set;}

        public Output()
        {
            this.listaAssinaturas = new List<AssinaturaDTO>();
        }
        
        public void converterDa(List<SBQQ__Subscription__c> assinaturasAtivas) {

            // Output verificar = new Output();
            for (SBQQ__Subscription__c assinatura : assinaturasAtivas) {
                //if(!Test.isRunningTest())
                if(assinatura.SBQQ__CoveredAssets__r.size() == 0)// && !Test.isRunningTest())
                {
                    continue;
                }
                //verificar.verificarDiariasDisponiveis(assinatura.SBQQ__CoveredAssets__r.size());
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

                this.listaAssinaturas.add(assinaturaDTO);
            }
        }

        // public void verificarDiariasDisponiveis(Integer diariasDisponiveis) 
        // {
        //     if(diariasDisponiveis <= 0)
        //     {
        //         continue;
        //     }
        // }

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
    }

    public class QuartoDTO 
    {
        @AuraEnabled public List<TarifaDTO> tarifas {get; set;}
    }

    public class TarifaDTO 
    {    
        @AuraEnabled public Integer quantidade {get; set;}
        @AuraEnabled public String classificacao {get; set;}
        @AuraEnabled public Decimal TotalAfterTax {get; set;}
    }
}