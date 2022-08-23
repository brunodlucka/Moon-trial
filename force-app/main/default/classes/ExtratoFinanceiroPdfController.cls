public class ExtratoFinanceiroPdfController {

    public GerenciaFaturaVindiUseCase.DetalhesFaturaDTO detalhesFatura {get; set;}
    public String hoje {get; set;}
    public Boolean renderizar {get; set;}
    public String nome {get; set;}
    public String cpf {get; set;}

    public ExtratoFinanceiroPdfController() {
        Id contaId = System.currentPageReference().getParameters().get('contaId');
        String nome = System.currentPageReference().getParameters().get('nome');
        String cpf = System.currentPageReference().getParameters().get('cpf');

        this.detalhesFatura = new GerenciaFaturaVindiUseCase().consultarFaturasPeloIdDaConta(contaId);

        this.renderizar = !this.detalhesFatura.faturas.isEmpty();

        if(renderizar) {
            this.hoje = Datetime.now().format();
            this.nome = nome;
            this.cpf = cpf;
        }
    }
}