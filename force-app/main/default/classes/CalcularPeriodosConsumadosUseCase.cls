public class CalcularPeriodosConsumadosUseCase {

    Log log;
    FaturaVindiCallout faturaCallout;
    AssinaturaVindiCallout assinaturaCallout;
    PeriodoVindiCallout periodoCallout;

    AssinaturaVindiCallout.ProductItem productItem;
    String assinaturaVindiId;
    Integer productItemVindiId;
    Integer usos;
    Integer divergencia;

    Map<Integer, FaturaVindiCallout.Period> mapaDePeriodosFaturadosPorCiclo;

    public CalcularPeriodosConsumadosUseCase(Log log, String assinaturaVindiId, AssinaturaVindiCallout.ProductItem productItem) {

        this.log = log;
        this.faturaCallout = new FaturaVindiCallout(this.log);
        this.assinaturaCallout = new AssinaturaVindiCallout(this.log);
        this.periodoCallout = new PeriodoVindiCallout(this.log);
        this.productItem = productItem;
        this.assinaturaVindiId = assinaturaVindiId;
        this.productItemVindiId = productItem.Id;
        this.usos = productItem.uses;
        this.divergencia = 0;
        this.mapaDePeriodosFaturadosPorCiclo = new Map<Integer, FaturaVindiCallout.Period>();
    }

    public AssinaturaVindiCallout.ProductItem calcular() {

        System.debug('Início do processo de cálculo.');
        System.debug('Usos::: ' + this.usos);
        System.debug('Divergência::: ' + this.divergencia);

        montarMapaDePeriodosFaturadosPorCiclo();
        System.debug('Mapa de períodos faturados por ciclo::: ' + this.mapaDePeriodosFaturadosPorCiclo);
        calcularDivergenciaDeCiclos();
        System.debug('Divergência após cálculo::: ' + this.divergencia);
        calcularQuantidadeDePeriodosConsumados();

        System.debug('Uso sendo retornado::: ' + this.usos);

        this.productItem.uses = this.usos;

        return this.productItem;
    }

    public Boolean existePeriodoAbertoNaoFaturado() {

        List<PeriodoVindiCallout.Period> periodos = periodoCallout.listarPeriodosPeloIdAssinatura(assinaturaVindiId);
        
        Integer periodoMaisRecenteId = periodos[0].id;

        PeriodoVindiCallout.VindiUsageResponse usageResponse = periodoCallout.obterUsosPorPeriodo(periodoMaisRecenteId);

        for(PeriodoVindiCallout.Usage usage : usageResponse.usages) {
            if(usage.bill == null) {
                return true;
            }
        }

        return false;
    }

    public void montarMapaDePeriodosFaturadosPorCiclo() {

        FaturaVindiCallout.BillResponse billResponse = faturaCallOut.consultarTodasAsFaturasPorAssinatura(assinaturaVindiId);
        System.debug('Quantidade de faturas obtidas::: ' + billResponse.bills.size());

        for(FaturaVindiCallout.BillExtension bill : billResponse.bills) {
            this.mapaDePeriodosFaturadosPorCiclo.put(Integer.valueOf(bill.period.cycle), bill.period);
        }
    }

    public void calcularDivergenciaDeCiclos() {
        this.divergencia = this.usos - this.mapaDePeriodosFaturadosPorCiclo.size();
    }

    public FaturaVindiCallout.Period obterUltimoPeriodoFaturado() {

        Set<Integer> chaves = mapaDePeriodosFaturadosPorCiclo.keySet();

        List<Integer> listaDeChavesParaOrdenacao = new List<Integer>(chaves);
        listaDeChavesParaOrdenacao.sort();

        Integer maiorNumero = listaDeChavesParaOrdenacao[listaDeChavesParaOrdenacao.size() -1];

        FaturaVindiCallout.Period ultimoPeriodoFaturado = mapaDePeriodosFaturadosPorCiclo.get(maiorNumero);

        return ultimoPeriodoFaturado;
    }

    public void calcularQuantidadeDePeriodosConsumados() {

        System.debug('Calculando quantidade de períodos consumados');

        FaturaVindiCallout.Period ultimoPeriodoFaturado = obterUltimoPeriodoFaturado();
        Date fimDoPeriodoMaisRecente = Date.valueOf(ultimoPeriodoFaturado.end_at);
        System.debug('Fim do período mais recente::: ' + fimDoPeriodoMaisRecente);

        PeriodoVindiCallout.VindiPeriodResponse periodResponse = periodoCallout.obterPeriodosFuturos(this.assinaturaVindiId, fimDoPeriodoMaisRecente);
        System.debug('Quantidade de períodos no futuro::: ' + periodResponse.periods.size());

        for(PeriodoVindiCallout.Period periodo : periodResponse.periods) {

            PeriodoVindiCallout.VindiUsageResponse usageResponse = periodoCallout.obterUsosPorPeriodo(periodo.Id);

            for(PeriodoVindiCallout.Usage usage : usageResponse.usages) {

                if(usage.product_item.id != productItemVindiId) {
                    System.debug('Usage não possuí o produto alterado, continue');
                    continue;
                }

                if(usage.bill == null) {
                    System.debug('Usage possuí o produto alterado, decrementando');
                    this.usos--;
                }
            }
        }
    }
}