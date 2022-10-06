public class ConsultaOportunidadesBotUseCase {

    public static final String GANHA = 'Ganha';
    public static final String PERDIDA = 'Perdida';
    public static final String ANALISE = 'Analise';

    OpportunityRepository opportunityRepo;

    public ConsultaOportunidadesBotUseCase() {
        this.opportunityRepo = new OpportunityRepository();
    }

    public Output consultarDa(Account conta) {
        Date diaFechadoRecente = Date.today().addDays(-(ConfiguracaoEmpresaUtils.obterDiasParaBuscarOportunidadesFechadas()));

        List<Opportunity> opps = this.opportunityRepo.obterOportunidadesAbertasOuFechadasRecentementeDa(conta, diaFechadoRecente);
        Output output = new Output();
        output.converterDa(opps);

        return Output;
    }

    public String verificarFase(Oportunidade oportunidadeEscolhida) {
        if(oportunidadeEscolhida.fase == OpportunityPickListsValues.FECHADOGANHO) {
            return GANHA;
        }
        else if(oportunidadeEscolhida.fase == OpportunityPickListsValues.FECHADOPERDIDO) {
            return PERDIDA;
        }
        return ANALISE;
    }

    public class Output {
        public List<Oportunidade> oportunidades;
        private QuoteLineRepository quotelineRepo;

        public Output() {
            this.oportunidades = new List<Oportunidade>();
            this.quotelineRepo = new QuoteLineRepository();
        }

        public void converterDa(List<Opportunity> opps) {
            List<String> quotesIds = obterIdsDasCotacoesPrimarias(opps);
            List<SBQQ__QuoteLine__c> linhasDeCotacao = this.quotelineRepo.obterPorCotacao(quotesIds);

            Map<String, List<SBQQ__QuoteLine__c>> linhasDeCotacaoPorQuoteIdMap = preencherMapaDeLinhasDeCotacaoPorIdDeCotacao(quotesIds, linhasDeCotacao);

            for(Opportunity opp : opps) {
                List<SBQQ__QuoteLine__c> linhasDaOpp = linhasDeCotacaoPorQuoteIdMap.get(opp.SBQQ__PrimaryQuote__c);

                Oportunidade oportunidade = new Oportunidade();
                oportunidade.id = opp.Id;
                oportunidade.nome = opp.Name;
                oportunidade.fase = opp.StageName;
                oportunidade.tipoOportunidade = opp.Tipo_da_Oportunidade__c;
                oportunidade.dataCriacao = opp.CreatedDate.format().substringBefore(' ');

                if(linhasDaOpp == null || linhasDaOpp.isEmpty()) {
                    oportunidade.planos = 'Até o momento nenhum plano foi inserido na oportunidade';
                    oportunidade.valor = 'R$ 0,00';
                    oportunidade.valorDeAdesao = 'R$ 0,00';
                    this.oportunidades.add(oportunidade);
                    continue;
                }

                Decimal valorDaOppSemAdesao = obterValorTotalDaOppSemAdesao(opp, linhasDaOpp);

                if(valorDaOppSemAdesao != null) {
                    oportunidade.valor = formatarPtBr(valorDaOppSemAdesao);
                    Decimal valorDeAdesao = obterValorDaCotacao(opp) - valorDaOppSemAdesao;
                    oportunidade.valorDeAdesao = formatarPtBr(valorDeAdesao);
                }

                oportunidade.planos = linhasDaOpp != null ? montarListaDePlanos(linhasDaOpp) : '';

                this.oportunidades.add(oportunidade);
            }
        }

        private Decimal obterValorTotalDaOppSemAdesao(Opportunity opp, List<SBQQ__QuoteLine__c> linhasDaOpp) {
            Decimal valorDaCotacao = obterValorDaCotacao(opp);
            if(valorDaCotacao == null) {return null;}

            SBQQ__QuoteLine__c linhaAdesao = obterLinhaDeAdesao(linhasDaOpp);

            Decimal valorDeAdesao = linhaAdesao != null ? obterValorTotal(linhaAdesao) : 0;
            return valorDaCotacao - valorDeAdesao;
        }

        private SBQQ__QuoteLine__c obterLinhaDeAdesao(List<SBQQ__QuoteLine__c> linhasDaOpp) {
            SBQQ__QuoteLine__c linhaAdesao;
            for(SBQQ__QuoteLine__c linha : linhasDaOpp) {
                if(isAdesao(linha)) {
                    linhaAdesao = linha;
                    break;
                }
            }
            return linhaAdesao;
        }

        private String montarListaDePlanos(List<SBQQ__QuoteLine__c> linhas) {
            List<String> textos = new List<String>();

            for(SBQQ__QuoteLine__c linha : linhas) {
                if(!isAdesao(linha)) {
                    textos.add(montarTexto(linha));
                }
            }

            return String.join(textos, '\n \n');
        }

        private String montarTexto(SBQQ__QuoteLine__c linha) {
            return String.format(obterModeloDoTexto(), new List<String> {
                obterNomeDoProduto(linha),
                obterQuantidadeDeDiarias(linha),
                obterValorMensal(linha)
            });
        }

        private Map<String, List<SBQQ__QuoteLine__c>> preencherMapaDeLinhasDeCotacaoPorIdDeCotacao(List<String> quotesIds, List<SBQQ__QuoteLine__c> linhasDeCotacao) {
            Map<String, List<SBQQ__QuoteLine__c>> linhasDeCotacaoPorQuoteIdMap = new Map<String, List<SBQQ__QuoteLine__c>>();

            for(SBQQ__QuoteLine__c linha : linhasDeCotacao) {
                String quoteId = obterQuoteIdDaLinha(quotesIds, linha);
                if(linhasDeCotacaoPorQuoteIdMap.containsKey(quoteId)) {
                    linhasDeCotacaoPorQuoteIdMap.get(quoteId).add(linha);
                }
                else {
                    linhasDeCotacaoPorQuoteIdMap.put(quoteId, new List<SBQQ__QuoteLine__c>{linha});
                }
            }

            return linhasDeCotacaoPorQuoteIdMap;
        }

        private String obterQuoteIdDaLinha(List<String> quotesIds, SBQQ__QuoteLine__c linha) {
            String quoteIdReturn;
            for(String quoteId : quotesIds) {
                if(linha.SBQQ__Quote__c == quoteId) {
                    quoteIdReturn = quoteId;
                    break;
                }
            }
            return quoteIdReturn;
        }

        private List<String> obterIdsDasCotacoesPrimarias(List<Opportunity> opps) {
            List<String> quotesIds = new List<String>();
            for(Opportunity opp : opps) {
                quotesIds.add(opp.SBQQ__PrimaryQuote__c);
            }
            return quotesIds;
        }

        private String formatarPtBr(Decimal valorEmDecimal) {
            if(valorEmDecimal == null) {
                return 'RS 0,00';
            }
            String valor = valorEmDecimal.format();
            String cents = valor.SubstringAfter(',');

            if(cents.length() == 0) {
                return 'R$ ' + valor + ',00';
            }

            if(cents.length() == 1) {
                cents = cents + '0';
            }

            valor = valor.substringBefore(',');

            return 'R$ ' + valor + ',' + cents;
        }

        private String obterModeloDoTexto() {return 'Plano: {0}, Quantidade de Diárias: {1}, Valor Mensal: {2}';}
        private Decimal obterValorDaCotacao(Opportunity opp) {return opp.SBQQ__PrimaryQuote__r.SBQQ__NetAmount__c;}
        private Boolean isAdesao(SBQQ__QuoteLine__c linha) {return linha.SBQQ__ProductCode__c == ConfiguracaoEmpresaUtils.PRODUTO_TAXA_ADESAO;}
        private String obterNomeDoProduto(SBQQ__QuoteLine__c linha) {return linha.SBQQ__ProductName__c;}
        private String obterQuantidadeDeDiarias(SBQQ__QuoteLine__c linha) {return String.valueOf(linha.SBQQ__Quantity__c).substringBefore('.');}
        private String obterValorMensal(SBQQ__QuoteLine__c linha) {return formatarPtBr(linha.Valor_Mensal__c);}
        private Decimal obterValorTotal(SBQQ__QuoteLine__c linha) {return linha.SBQQ__NetTotal__c;}
    }

    public class Oportunidade {
        public String id;
        public String nome;
        public String fase;
        public String tipoOportunidade;
        public String valor;
        public String valorDeAdesao;
        public String dataCriacao;
        public String planos;
    }
}