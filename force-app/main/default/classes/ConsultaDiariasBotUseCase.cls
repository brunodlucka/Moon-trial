public class ConsultaDiariasBotUseCase {

    AssetRepository assetRepo;
    Resultado resultado;

    public ConsultaDiariasBotUseCase() {
        this.assetRepo = new AssetRepository();
        this.resultado = new Resultado();
    }

    public Resultado consultarDa(Account conta) {
        List<String> assetStatus = new List<String>{AssetPickListsValues.DISPONIVEL,
                                                    AssetPickListsValues.INDISPONIVEL,
                                                    AssetPickListsValues.UTILIZADO,
                                                    AssetPickListsValues.CONVERTIDO};

        List<Asset> ativos = this.assetRepo.obterPor(conta.Id, assetStatus);

        return this.resultado.preencher(ativos);
    }

    public Resultado consultarDa(ConsultaAssinaturasBotUseCase.Assinatura assinatura) {
        List<Asset> ativos = this.assetRepo.obterPor(new List<String>{assinatura.Id});

        return this.resultado.preencher(ativos);
    }

    public class Resultado {
        public List<Asset> ativos;
        public Integer numAtivosDisponiveis = 0;
        public Integer numAtivosUtilizados = 0;
        
        public Resultado preencher(List<Asset> ativos) {
            for (Asset asset : ativos) {
                if(isDisponivel(asset)) {
                    this.numAtivosDisponiveis++;
                }
                else if(isUtilizado(asset)) {
                    this.numAtivosUtilizados++;
                }
            }
            this.ativos = ativos;

            return this;
        }

        private Boolean isDisponivel(Asset asset) {return asset.Status == AssetPickListsValues.DISPONIVEL;}
        private Boolean isUtilizado(Asset asset) {return asset.Status == AssetPickListsValues.UTILIZADO || asset.Status == AssetPickListsValues.CONVERTIDO;}
    }
}