/**
 * @author Paulo Henrique @ Montreal
 * @date 24/01/2024
 * @description Batch para retentativa de realizar a criação de nota de saida (parcela única) no SAP
 *               para os cenários que falharam no momento da criação do item de Manutenção de Taxa de prorrogação do Salesforce.
 */

public class GerarParcelaTaxaProrrogacaoSAPScheduler implements Database.Batchable<SObject>, Database.AllowsCallouts, Schedulable {
  
  private static final Integer BATCH_SIZE_DEFAULT = 1;
  
  Log log;
  ItemDeManutencaoRepository itemManutencaoRepository;

  public GerarParcelaTaxaProrrogacaoSAPScheduler() {
    this.log = new Log();
    this.itemManutencaoRepository = new ItemDeManutencaoRepository();

  }

  public void execute(SchedulableContext ctx) {
    Database.executeBatch(this, 1); // não alterar o BatchSize
  }

  public List<Item_de_manutencao__c> start(Database.BatchableContext bc) {
    List<Item_de_manutencao__c> items = this.itemManutencaoRepository.obterTaxasDeProrrogacaoSemParcelaSap();
    System.debug('encontrados ' + items.size() + ' taxas sem parcelao');
    return items;
  }

  private GerarParcelaTaxaProrrogacaoSAPUseCase.ParametrosEntrada converterEmParametro(Item_de_manutencao__c item) {
    GerarParcelaTaxaProrrogacaoSAPUseCase.ParametrosEntrada entrada = new GerarParcelaTaxaProrrogacaoSAPUseCase.ParametrosEntrada();
      entrada.log = this.log; //FIXME: criar um contexto para diminuir a quantidade de objetos que é instanciado.
      entrada.itemDeManutencao = item;
      entrada.assinatura = item.Assinatura__r;
      entrada.casoProrrogacao = item.Caso__r;
      entrada.mesesProrrogados = Integer.valueOf(item.Assinatura__r.Quant_total_de_meses_prorrogados__c);

    return entrada;
  }

  public void execute(
    Database.BatchableContext bc,
    List<Item_de_manutencao__c> parameters
  ) {
    GerarParcelaTaxaProrrogacaoSAPUseCase.ParametrosEntrada parameter;
    try {
      if (parameters.isEmpty()) {
        return;
      }

      parameter = converterEmParametro(parameters.get(0));
     
      new GerarParcelaTaxaProrrogacaoSAPUseCase(parameter)
        .iniciar();

      this.itemManutencaoRepository.atualizar(parameter.itemDeManutencao);

    

    } catch (Exception ex) {
      log.excecaoSemSalvar(ex);
      
    }
    finally {
      log.salvar();
    }
  }

  public void finish(Database.BatchableContext bc) {
    System.debug('Finalizou batch de criar Parcelas no SAP.');
  }

  public class SchedulableJobContext {

    

    public Integer batchSize {get; private set; }

    public SchedulableJobContext(Integer batchSize) {

      batchSize = Math.max(BATCH_SIZE_DEFAULT, batchSize); 

    } 
    
  }

  public interface ISchedulableJobContextBuilder {

    GerarParcelaTaxaProrrogacaoSAPScheduler.ISchedulableJobContextBuilder AddLogging();

  }

  private class SchedulableJobContextBuilder implements ISchedulableJobContextBuilder {

    public Log log {get; private set; }
    public GerarParcelaTaxaProrrogacaoSAPScheduler.ISchedulableJobContextBuilder AddLogging() {
      return this;
    }
  }
}
