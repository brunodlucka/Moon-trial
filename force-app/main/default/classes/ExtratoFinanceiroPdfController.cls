public class ExtratoFinanceiroPdfController {

    public GerenciaFaturaVindiUseCase.DetalhesFaturaDTO detalhesFatura {get; set;}
    public String hoje {get; set;}
    public Boolean renderizar {get; set;}
    public String nome {get; set;}
    public String cpf {get; set;}
    public Date dataInicio {get; set;}
    public Date dataFim {get; set;}
    public Log log {get; set;}

    public ExtratoFinanceiroPdfController() { 
        Id contaId = System.currentPageReference().getParameters().get('contaId');
        String nome = System.currentPageReference().getParameters().get('nome');
        String cpf = System.currentPageReference().getParameters().get('cpf');

        String strDataInicio = System.currentPageReference().getParameters().get('dataInicio');
        String strDataFim = System.currentPageReference().getParameters().get('dataFim');
        this.dataInicio = String.isNotEmpty(strDataInicio) ? Date.valueOf(strDataInicio) : null;
        this.dataFim = String.isNotEmpty(strDataFim) ? Date.valueOf(strDataFim) : null;

        System.debug('PDF CONTROLLER contaId --> ' + contaId);
        System.debug('PDF CONTROLLER nome --> ' + nome);
        System.debug('PDF CONTROLLER cpf --> ' + cpf);
        System.debug('PDF CONTROLLER this.dataInicio --> ' + this.dataInicio);
        System.debug('PDF CONTROLLER this.dataFim --> ' + this.dataFim);

        this.log = new Log();
        this.detalhesFatura = new GerenciaFaturaVindiUseCase(this.log).consultaFaturasPaginadasPeloIdDaConta(contaId, this.dataInicio, this.dataFim);
        this.log.setContaId(contaId);

        this.renderizar = !this.detalhesFatura.faturas.isEmpty();

        if(renderizar) {
            this.hoje = Datetime.now().format();
            this.nome = nome;
            this.cpf = cpf;
        }
    }

    public void salvarLog() {
        this.log.salvar();
    }
}