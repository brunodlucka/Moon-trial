public without sharing class MarcarReservaOmnibeesController {
    public static final String MENSAGEM_DE_SUCESSO = 'A reserva foi efetuada com sucesso!';

    @AuraEnabled
    public static SaidaDTO executar (EntradaDTO entrada) {
        SaidaDTO saida = new SaidaDTO();

        try {
            MarcarReservaOmnibeesUseCase.Input entradaUseCase = converterEntrada(entrada);

            MarcarReservaOmnibeesUseCase marcarReservaOmnibeesUseCase = new MarcarReservaOmnibeesUseCase();

            marcarReservaOmnibeesUseCase.definirHospedeFactory(new HospedeFactory());
            marcarReservaOmnibeesUseCase.definirResgateFactory(new ResgateFactory());
            marcarReservaOmnibeesUseCase.definirCasoRepository(new CaseRepository());
            MarcarReservaOmnibeesUseCase.definirAtivoRepository(new AssetRepository());
            marcarReservaOmnibeesUseCase.definirUsuarioRepository(new UserRepository());
            marcarReservaOmnibeesUseCase.definirResgateRepository(new ResgateRepository());
            marcarReservaOmnibeesUseCase.definirHospedeRepository(new HospedeRepository());
            marcarReservaOmnibeesUseCase.definirAdministracaoHotelariaRepository(new AdministracaoHotelariaRepository());
            marcarReservaOmnibeesUseCase.definirMarcarReservaOmnibeesFacade(new MarcarReservaOmnibeesFacade(
                new MarcarReservaOmnibeesCallout(),
                new DisponibilidadeHoteisOmnibeesCallout()
            ));

            MarcarReservaOmnibeesUseCase.executar(entradaUseCase);

            SucessoDTO sucesso = new SucessoDTO();

            sucesso.definirMensagem(MENSAGEM_DE_SUCESSO);

            saida.definirSucesso(sucesso);
        } catch (Exception ex) {
            ErroDTO erro = new ErroDTO();

            erro.definirMensagem(ex.getMessage());

            saida.definirErro(erro);
        }

        return saida;
    }

    private static CriancaOmnibees converterCrianca (CriancaDTO criancaDTO) {
        CriancaOmnibees crianca = new CriancaOmnibees();

        crianca.definirIdade(criancaDTO.idade);

        return crianca;
    }

    private static List<CriancaOmnibees> converterCriancas (List<CriancaDTO> criancasDTOs) {
        List<CriancaOmnibees> criancas = new List<CriancaOmnibees>();

        for (CriancaDTO criancaDTO : criancasDTOs) {
            criancas.add(converterCrianca(criancaDTO));
        }

        return criancas;
    }

    private static HospedesOmnibees converterHospedesDoQuarto (HospedesDTO hospedesDoQuartoDTO) {
        HospedesOmnibees hospedesDoQuarto = new HospedesOmnibees();

        hospedesDoQuarto.definirAdultos(hospedesDoQuartoDTO.adultos);
        hospedesDoQuarto.definirCriancas(converterCriancas(hospedesDoQuartoDTO.criancas));

        return hospedesDoQuarto;
    }

    private static List<HospedesOmnibees> converterHospedesDosQuartos (List<HospedesDTO> hospedesDosQuartosDTOs) {
        List<HospedesOmnibees> hospedesDosQuartos = new List<HospedesOmnibees>();

        for (HospedesDTO hospedesDoQuartoDTO : hospedesDosQuartosDTOs) {
            hospedesDosQuartos.add(converterHospedesDoQuarto(hospedesDoQuartoDTO));
        }

        return hospedesDosQuartos;
    }

    private static List<QuartoTarifadoOmnibees> converterQuartosEscolhidos (QuartosEscolhidosDTO quartoEscolhidoDTO) {
        List<QuartoTarifadoOmnibees> quartosTarifados = new List<QuartoTarifadoOmnibees>();

        for (Integer indice = 0; indice < quartoEscolhidoDTO.quantidade; indice++) {
            QuartoTarifadoOmnibees quartoTarifado = new QuartoTarifadoOmnibees();

            quartoTarifado.definirIdDaTarifa(quartoEscolhidoDTO.idDaTarifa);
            quartoTarifado.definirIdDoQuarto(quartoEscolhidoDTO.idDoQuarto);

            quartosTarifados.add(quartoTarifado);
        }

        return quartosTarifados;
    }

    private static List<QuartoTarifadoOmnibees> converterQuartosTarifados (List<QuartosEscolhidosDTO> quartosEscolhidosDTOs) {
        List<QuartoTarifadoOmnibees> quartosTarifados = new List<QuartoTarifadoOmnibees>();

        for (QuartosEscolhidosDTO quartosEscolhidosDTO : quartosEscolhidosDTOs) {
            quartosTarifados.addAll(converterQuartosEscolhidos(quartosEscolhidosDTO));
        }

        return quartosTarifados;
    }

    private static MarcarReservaOmnibeesUseCase.Input converterEntrada (EntradaDTO entradaController) {
        MarcarReservaOmnibeesUseCase.Input entradaUseCase = new MarcarReservaOmnibeesUseCase.Input();

        entradaUseCase.definirIdDoCaso(entradaController.idDoCaso);
        entradaUseCase.definirDataDeCheckIn(entradaController.dataDeCheckIn);
        entradaUseCase.definirDataDeCheckOut(entradaController.dataDeCheckOut);
        entradaUseCase.definirCodigoDoHotel(entradaController.codigoDoHotel);
        entradaUseCase.definirHospedesDosQuartos(converterHospedesDosQuartos(entradaController.hospedesDosQuartos));
        entradaUseCase.definirQuartosTarifados(converterQuartosTarifados(entradaController.quartosEscolhidos));

        return entradaUseCase;
    }

    public class EntradaDTO {
        @AuraEnabled
        public Id idDoCaso { get; set; }

        @AuraEnabled
        public Integer codigoDoHotel { get; set; }

        @AuraEnabled
        public Date dataDeCheckIn { get; set; }

        @AuraEnabled
        public Date dataDeCheckOut { get; set; }

        @AuraEnabled
        public List<HospedesDTO> hospedesDosQuartos { get; set; }

        @AuraEnabled
        public List<QuartosEscolhidosDTO> quartosEscolhidos { get; set; }
    }

    public class HospedesDTO {
        @AuraEnabled
        public Integer adultos { get; set; }

        @AuraEnabled
        public List<CriancaDTO> criancas { get; set; }
    }

    public class CriancaDTO {
        @AuraEnabled
        public Integer idade { get; set; }
    }

    public class QuartosEscolhidosDTO {
        @AuraEnabled
        public Integer idDoQuarto { get; set; }

        @AuraEnabled
        public Integer idDaTarifa { get; set; }

        @AuraEnabled
        public Integer quantidade { get; set; }
    }

    public class SaidaDTO {
        @AuraEnabled
        public SucessoDTO sucesso;

        @AuraEnabled
        public ErroDTO erro;

        public void definirSucesso (SucessoDTO sucesso) {
            this.sucesso = sucesso;
        }

        public void definirErro (ErroDTO erro) {
            this.erro = erro;
        }
    }

    public class SucessoDTO {
        @AuraEnabled
        public String mensagem;

        public void definirMensagem (String mensagem) {
            this.mensagem = mensagem;
        }
    }

    public class ErroDTO {
        @AuraEnabled
        public String mensagem;

        public void definirMensagem (String mensagem) {
            this.mensagem = mensagem;
        }
    }
}