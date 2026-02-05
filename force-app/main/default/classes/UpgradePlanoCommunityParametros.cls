/**
 * Classe de parâmetros que transita os dados entre Controller e UseCase do processo de upgrade de plano pela comunidade.
 * Autor: Leonardo Barão
 * Data: 22/12/2023
 */
global class UpgradePlanoCommunityParametros {
    global String assinaturaId { get; set; }
    global String casoId { get; set; }
    global String novoPlanoId { get; set; }
    global String contaId { get; set; }
    global Decimal credito { get; set; }
    global Decimal totalCiclos { get; set; }
    global Decimal cicloAtual { get; set; }
    global Decimal mensalidadePlanoUpgrade { get; set; }
    global Integer quantidadeDiariasUpgrade { get; set; }
    global Integer diariasRestantesContratadasDoPlanoAtual { get; set; }
    global String assinaturaEscolhida { get;set; }
}