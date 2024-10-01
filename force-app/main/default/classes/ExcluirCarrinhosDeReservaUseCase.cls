public class ExcluirCarrinhosDeReservaUseCase {

    List<Resgate__c> resgatesCriados;
    CarrinhoDeReservaRepository carrinhoRepo;

    public ExcluirCarrinhosDeReservaUseCase(List<Resgate__c> resgatesCriados) {
        this.resgatesCriados = resgatesCriados;
        this.carrinhoRepo = new CarrinhoDeReservaRepository();
    }

    public void executar() {
        Set<Id> idContas = new Set<Id>();
        for(Resgate__c resgate : this.resgatesCriados) {
            if(resgate.Conta__c != null) idContas.add(resgate.Conta__c);
        }

        if(idContas.size() > 0) buscarRegistrosParaExclusao(idContas);
    }

    private void buscarRegistrosParaExclusao(Set<Id> idContas){
        List<CarrinhoReserva__c> carrinhosParaExclusao = this.carrinhoRepo.obterPorContas(idContas);
        if(carrinhosParaExclusao.size() > 0) this.carrinhoRepo.excluir(carrinhosParaExclusao);
    }
}