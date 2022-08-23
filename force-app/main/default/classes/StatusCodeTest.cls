@IsTest
public class StatusCodeTest {
    @IsTest
    public static void testaStatusDeSucesso () {
        List<Integer> statusDeSucesso = new List<Integer> {
            StatusCode.OK,
            StatusCode.CREATED
        };

        for (Integer status : statusDeSucesso) {
            System.assert(status >= 200 && status <= 299, 'O status de sucesso deve estar entre 200 e 299.');
        }
    }

    @IsTest
    public static void testaStatusDeErroDoCliente () {
        List<Integer> statusDeErroDoCliente = new List<Integer> {
            StatusCode.BAD_REQUEST,
            StatusCode.NOT_FOUND
        };


        for (Integer status : statusDeErroDoCliente) {
            System.assert(status >= 400 && status <= 499, 'O status de erro do cliente deve estar entre 400 e 499');
        }
    }

    @IsTest
    public static void testaStatusDeErroDoServidor () {
        List<Integer> statusDeErroDoServidor = new List<Integer> {
            StatusCode.INTERNAL_SERVER_ERROR
        };

        for (Integer status : statusDeErroDoServidor) {
            System.assert(status >= 500 && status <= 599, 'O status de sucesso deve estar entre 500 e 599');
        }
    }
}