public class ControleAdimplenciaVindiUseCase {
    private AccountRepository repositiorioDeConta;
    private FaturaVindiCallout faturaVindiCallout;
    private DateTime dataChecagem;

    private static final Boolean ADIMPLENTE = true;
    private static final Boolean INADIMPLENTE = false;

    public ControleAdimplenciaVindiUseCase(DateTime dataChecagem) {
        this.dataChecagem = dataChecagem;
        repositiorioDeConta = new AccountRepository();
        faturaVindiCallout = new FaturaVindiCallout();
    }

    public ControleAdimplenciaVindiUseCase() {
        this.dataChecagem = Datetime.now();
        repositiorioDeConta = new AccountRepository();
        faturaVindiCallout = new FaturaVindiCallout();
    }

    public Boolean consultarPeloIdDaConta (String idDaConta) {
        Account conta = repositiorioDeConta.obterPorId(idDaConta);

        if (conta == null) {
            throw new ContaNaoEncontradaException('A conta `' + idDaConta + '` não foi encontrada.');
        }

        if (conta.Id_Vindi__c == null) {
            throw new ContaSemIdVindiException('O ID da Vindi está nulo.');
        }

        return consultar(conta.Id_Vindi__c);
    }

    public Boolean consultar(String idVindi) {
        FaturaVindiCallout.BillResponse resposta = faturaVindiCallout.consultarFaturasEmAberto(idVindi);

        if (resposta.bills?.size() == 0) {return ADIMPLENTE;}
        // Optei por manter essa regra aqui, mesmo tentado a trazer ela pra dentro do FaturaVindiCallout.BillResponse 
        
       resposta.bills.sort(new AscBillExtensionComparator());
        
        for(FaturaVindiCallout.BillExtension fatura : resposta.bills) {
            if(atendeuRequisitosParaSerConsideradoInadimplente(fatura)) {
                return INADIMPLENTE;
            }
        }
        return ADIMPLENTE;
    }

    private Boolean atendeuRequisitosParaSerConsideradoInadimplente(FaturaVindiCallout.BillExtension fatura) {
        
        if(fatura?.period?.end_at < fatura.created_at) return true; // fatura foi gerada no futuro para um período no passado.

        FaturaVindiCallout.Charge cobranca = fatura.getOriginalCharge();

        if(cobranca?.isCartaoDeCredito()) return true;

        Integer compensacaoBancaria = cobranca.isCartaoDeCredito() ? 0 : ConfiguracaoEmpresaUtils.obterHorasParaCompensacaoBancaria();

       DateTime dataLimiteAdmplencia = CSUtils.offsetToLocalDateTime(cobranca.due_at.addHours(compensacaoBancaria));

        return dataLimiteAdmplencia < dataChecagem;
    }

    private Datetime obterDataDeVencimentoParametrizada() {
        Datetime dataHoraAtual = Datetime.now(); 
        Datetime dataHoraAtualLocal = Datetime.newInstanceGMT(dataHoraAtual.date(), dataHoraAtual.time()); 

        return dataHoraAtualLocal.addDays(-ConfiguracaoEmpresaUtils.obterDiaParaConsultarAdimplencia());
    }

    public class ContaSemIdVindiException extends Exception {}
    public class ContaNaoEncontradaException extends Exception {}

    public class AscBillExtensionComparator implements Comparator<FaturaVindiCallout.BillExtension> {
   
        public Integer compare(FaturaVindiCallout.BillExtension billLeft, FaturaVindiCallout.BillExtension billRight) { 

            return (Integer)(billLeft.created_at.getTime() - billRight.created_at.getTime());

        }
   
    }

  
}