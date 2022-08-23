public class ContaUtils {
    public static String obterPrimeiroNomeDaConta (Account conta) {
        return conta.Name.substringBefore(' ');
    }
}