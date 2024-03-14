public class CarenciaContratualUseCase {
    private static final String PAID = 'paid';

    ContratoPaiRepository contratoPaiRepo;
    FaturaVindiCallout vindiCallout;
    AssetRepository assetRepo;

    public CarenciaContratualUseCase() {
        this.contratoPaiRepo = new ContratoPaiRepository();
        this.vindiCallout = new FaturaVindiCallout();
        this.assetRepo = new AssetRepository();
    }

    public Resultado verificarCumprimentoDaCarencia(String contratoPaiId) {

        Contrato_Pai__c contratoPai = contratoPaiRepo.obterPorId(contratoPaiId);

        if(contratoPai.Carencia__c == null || contratoPai.Id_Assinatura_Vindi__c == null)
            throw new GenericException('Contrato Pai com carência não preenchida ou sem assinatura na vindi');

        FaturaVindiCallout.BillResponse billResponse = vindiCallout.consultarPor(contratoPai.Id_Assinatura_Vindi__c);
        Integer parcelasPagas = obterQuantidadeParcelasPagas(billResponse);
        Integer carencia = carenciaContratual(contratoPai);

        Resultado resultado = new Resultado();
        resultado.cumpriuCarencia = parcelasPagas >= carencia;

        if(resultado.cumpriuCarencia) {
            liberarAtivos(contratoPai);
            contratoPai.Em_Carencia_Contratual__c = false;
            contratoPaiRepo.atualizar(contratoPai);
        }

        this.vindiCallout.salvarLogs(contratoPai.Conta__c);
        return resultado;
    }

    private Integer carenciaContratual(Contrato_Pai__c contratoPai) {
        return Integer.valueOf(contratoPai.Carencia__c.substringBefore(' ').trim());
    }

    private Integer obterQuantidadeParcelasPagas(FaturaVindiCallout.BillResponse billResponse) {
        Integer quantidadeParcelasPagas = 0;
        for (FaturaVindiCallout.BillExtension bill : billResponse.bills) {
            if(bill.status == PAID){
                quantidadeParcelasPagas ++;
            }
        }
        return quantidadeParcelasPagas;
    }

    private void liberarAtivos(Contrato_Pai__c contratoPai) {
        List<String> status = new List<String>{AssetPickListsValues.INDISPONIVEL};
        List<Asset> ativos = this.assetRepo.obterPor(contratoPai.Conta__c, status);
        for (Asset ativo : ativos) {
            ativo.status = AssetPickListsValues.DISPONIVEL;
        }
        this.assetRepo.atualizar(ativos);
    }

    public class Resultado {
        public boolean cumpriuCarencia;
    }
}