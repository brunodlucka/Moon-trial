import { LightningElement, api } from 'lwc';
export default class CarrouselDeImagens extends LightningElement {
    indiceDaImagemAtual = 0;
    @api imagemhotel = [];
    @api imagensquarto = [];
    @api modo;
    @api
    imagens = [
        'https://i.picsum.photos/id/188/600/400.jpg?hmac=1CLel2OpoSS5--5rMF8RTsOOaGjBTEVuFDPaFa3uO3o',
        'https://i.picsum.photos/id/553/600/400.jpg?hmac=_hORVHdFVbrqIV3TtcZYlECU2JsPNavheQnHk3J35VM',
        'https://i.picsum.photos/id/1040/600/400.jpg?hmac=f04AuBrj5NUPfhBDKqwtsO9kL1UYeCqkEZDv9Ci9bo4',
        'https://i.picsum.photos/id/416/600/400.jpg?hmac=5OUdsida3qqI40zp4aEhUu7OD5rlWDjE-VeYFYLHSTI',
        'https://i.picsum.photos/id/472/600/400.jpg?hmac=MjZdXzKzW_Fvh1CRuLQ8InG-aVPeisNuvihMyq2cAAQ',
        'https://i.picsum.photos/id/188/600/400.jpg?hmac=1CLel2OpoSS5--5rMF8RTsOOaGjBTEVuFDPaFa3uO3o',
        'https://i.picsum.photos/id/553/600/400.jpg?hmac=_hORVHdFVbrqIV3TtcZYlECU2JsPNavheQnHk3J35VM',
        'https://i.picsum.photos/id/1040/600/400.jpg?hmac=f04AuBrj5NUPfhBDKqwtsO9kL1UYeCqkEZDv9Ci9bo4',
        'https://i.picsum.photos/id/416/600/400.jpg?hmac=5OUdsida3qqI40zp4aEhUu7OD5rlWDjE-VeYFYLHSTI',
        'https://i.picsum.photos/id/472/600/400.jpg?hmac=MjZdXzKzW_Fvh1CRuLQ8InG-aVPeisNuvihMyq2cAAQ',
        'https://i.picsum.photos/id/188/600/400.jpg?hmac=1CLel2OpoSS5--5rMF8RTsOOaGjBTEVuFDPaFa3uO3o',
        'https://i.picsum.photos/id/553/600/400.jpg?hmac=_hORVHdFVbrqIV3TtcZYlECU2JsPNavheQnHk3J35VM',
        'https://i.picsum.photos/id/1040/600/400.jpg?hmac=f04AuBrj5NUPfhBDKqwtsO9kL1UYeCqkEZDv9Ci9bo4',
        'https://i.picsum.photos/id/416/600/400.jpg?hmac=5OUdsida3qqI40zp4aEhUu7OD5rlWDjE-VeYFYLHSTI',
        'https://i.picsum.photos/id/472/600/400.jpg?hmac=MjZdXzKzW_Fvh1CRuLQ8InG-aVPeisNuvihMyq2cAAQ',
        'https://i.picsum.photos/id/188/600/400.jpg?hmac=1CLel2OpoSS5--5rMF8RTsOOaGjBTEVuFDPaFa3uO3o',
        'https://i.picsum.photos/id/553/600/400.jpg?hmac=_hORVHdFVbrqIV3TtcZYlECU2JsPNavheQnHk3J35VM',
        'https://i.picsum.photos/id/1040/600/400.jpg?hmac=f04AuBrj5NUPfhBDKqwtsO9kL1UYeCqkEZDv9Ci9bo4',
        'https://i.picsum.photos/id/416/600/400.jpg?hmac=5OUdsida3qqI40zp4aEhUu7OD5rlWDjE-VeYFYLHSTI',
        'https://i.picsum.photos/id/472/600/400.jpg?hmac=MjZdXzKzW_Fvh1CRuLQ8InG-aVPeisNuvihMyq2cAAQ',
    ];

    renderedCallback(){
        this.imagemAtual;
    }

    get imagensAprimoradas() {
        if(this.modo==1) {
            return this.imagensquarto.map((imagem, indiceDaImagem) => {
                return {
                    url: imagem,
                    atual: this.igualAoIndiceDaImagemAtual(indiceDaImagem),
                };
            });
        }
        else {
            return this.imagemhotel.map((imagem, indiceDaImagem) => {
                return {
                    url: imagem,
                    atual: this.igualAoIndiceDaImagemAtual(indiceDaImagem),
                };
            });
        }
    }

    get imagemAtual() {
        if(this.modo==1) {
            return `background-image: url(${this.imagensquarto[this.indiceDaImagemAtual]})`;
        }
        else {
            return `background-image: url(${this.imagemhotel[this.indiceDaImagemAtual]})`;
        }
    }

    get indiceDaPrimeiraImagem() {
        return 0;
    }

    get indiceDaUltimaImagem() {
        if(this.modo==1) {
            return this.imagensquarto.length - 1;
        }
        else {
            return this.imagemhotel.length - 1;
        }
    }

    get indiceDaImagemAnterior() {
        if (this.indiceDaImagemAtual == this.indiceDaPrimeiraImagem) {
            return this.indiceDaUltimaImagem;
        } else {
            return this.indiceDaImagemAtual - 1;
        }
    }

    get indiceDaImagemPosterior() {
        if (this.indiceDaImagemAtual == this.indiceDaUltimaImagem) {
            return this.indiceDaPrimeiraImagem;
        } else {
            return this.indiceDaImagemAtual + 1;
        }
    }

    igualAoIndiceDaImagemAtual(indiceDaImagem) {
        return indiceDaImagem === this.indiceDaImagemAtual;
    }

    botaoProximoFoiClicado() {
        this.definirIndiceDaImagemAtualERolar(this.indiceDaImagemPosterior);
    }

    botaoAnteriorFoiClicado() {
        this.definirIndiceDaImagemAtualERolar(this.indiceDaImagemAnterior);
    }

    imagemFoiClicada(event) {
        const indiceDaImagem = +event.target.dataset.indiceDaImagem;

        this.definirIndiceDaImagemAtualERolar(indiceDaImagem);
    }

    definirIndiceDaImagemAtual(indiceDaImagem) {
        this.indiceDaImagemAtual = indiceDaImagem;
    }

    definirIndiceDaImagemAtualERolar(indiceDaImagem) {
        this.definirIndiceDaImagemAtual(indiceDaImagem);
        this.rolarAteVisualizarImagemAtual(indiceDaImagem);
    }

    obterElementoDaImagem(indiceDaImagem) {
        return this.template.querySelector(`[data-indice-da-imagem="${indiceDaImagem}"]`);
    }

    rolarAteVisualizarImagemAtual(indiceDaImagem) {
        this.rolarAteVisualizarImagem(
            this.obterElementoDaImagem(indiceDaImagem)
        );
    }

    rolarAteVisualizarImagem(elementoDaImagem) {
        elementoDaImagem.scrollIntoView({
            block: "center",
            inline: "center",
        });
    }

    planoDeTrasFoiClicado() {
        this.fechar();
    }

    botaoFecharFoiClicado() {
        this.fechar();
    }

    fechar() {
        this.dispatchEvent(new CustomEvent('fechado'));
    }
}