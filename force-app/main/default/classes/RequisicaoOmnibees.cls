public abstract class RequisicaoOmnibees {
    private String EchoToken;
    private Datetime TimeStamp;
    private Integer Version;
    private String Target;
    private String PrimaryLangID;

    public RequisicaoOmnibees () {
        String target = ConfiguracaoEmpresaUtils.obterTargetOmnibees();

        this.EchoToken = UUID.generate();
        this.TimeStamp = Datetime.now();
        this.Version = 4;
        this.Target = target;
        this.PrimaryLangID = 'br';
    }

    public String obterEchoToken () {
        return EchoToken;
    }

    public Datetime obterTimeStamp () {
        return TimeStamp;
    }

    public Integer obterVersion () {
        return Version;
    }

    public String obterTarget () {
        return Target;
    }

    public String obterPrimaryLangID () {
        return PrimaryLangID;
    }

    public String converterParaJSON () {
        return JSON.serialize(this);
    }

    public Map<String, String> obterCabecalhos () {
        return new Map<String, String> {
            'Accept' => 'application/json',
            'Accept-Encoding' => 'gzip, deflate',
            'UserName' => '{!$Credential.UserName}',
            'Password' => '{!$Credential.Password}'
        };
    }
}