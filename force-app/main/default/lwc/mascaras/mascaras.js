const mascaraConta = (conta, banco) => {
  if((!conta) || (!banco)){
    return "";
  }
  
  if(banco == "caixa") {
    return conta
    .replace(/\D+/g, '')
    .replace(/(\d{7})(\d)/, '$1-$2')
    .replace(/(-\d{1})\d+?$/, '$1')
  }else if(banco == "banco_do_brasil") {
    return conta
    .replace(/\D+/g, '')
    .replace(/(\d{5})(\d)/, '$1-$2')
    .replace(/(-\d{1})\d+?$/, '$1')
  }else if(banco == "itau") {
    return conta
    .replace(/\D+/g, '')
    .replace(/(\d{5})(\d)/, '$1-$2')
    .replace(/(-\d{1})\d+?$/, '$1')
  }else if(banco == "santander") {
    return conta
    .replace(/\D+/g, '')
    .replace(/(\d{8})(\d)/, '$1-$2')
    .replace(/(-\d{1})\d+?$/, '$1')
  }else if(banco == "bradesco") {
    return conta
    .replace(/\D+/g, '')
    .replace(/(\d{7})(\d)/, '$1-$2')
    .replace(/(-\d{1})\d+?$/, '$1')
  }else if(banco == "banco_de_brasilia") {
    return conta
    .replace(/\D+/g, '')
    .replace(/(\d{9})(\d)/, '$1-$2')
    .replace(/(-\d{1})\d+?$/, '$1')
  }else if(banco == "banrisul") {
    return conta
    .replace(/\D+/g, '')
    .replace(/(\d{9})(\d)/, '$1-$2')
    .replace(/(-\d{1})\d+?$/, '$1')
  }
};

const mascaraAgencia = (agencia, banco) => {
  if((!agencia) || (!banco)){
    return "";
  }

  if(banco == 'bradesco'){
    return agencia
    .replace(/\D+/g, '')
    .replace(/(\d{4})(\d)/, '$1-$2')
    .replace(/(-\d{1})\d+?$/, '$1')
  }

  return agencia.replace(/\D+/g, '');
};

const mascaraTelefone = (value) => {
  if(!value){
    return "";
  }

  return value
  .replace(/\D+/g, '')
  .replace(/(\d{2})(\d)/, '($1) $2')
  .replace(/(\d{4})(\d)/, '$1-$2')
  .replace(/(\d{4})-(\d)(\d{4})/, '$1$2-$3')
  .replace(/(-\d{4})\d+?$/, '$1')
};

const mascaraCpf = (value) => {
  if(!value){
    return "";
  }

  return value
    .replace(/\D+/g, '')
    .replace(/(\d{3})(\d)/, '$1.$2')
    .replace(/(\d{3})(\d)/, '$1.$2')
    .replace(/(\d{3})(\d{1,2})/, '$1-$2')
    .replace(/(-\d{2})\d+?$/, '$1')
  };

const mascaraCep = (value) => {
  if(!value){
    return "";
  }

  return value
    .replace(/\D+/g, '')
    .replace(/(\d{5})(\d)/, '$1-$2')
    .replace(/(-\d{3})\d+?$/, '$1')
};

const mascaraCartaoCredito = (value) => {
  if(!value){
    return "";
  }

  return value
    .replace(/\D+/g, '')
    .replace(/(\d{4})(\d)/, '$1 $2')
    .replace(/(\d{4})(\d)/, '$1 $2')
    .replace(/(\d{4})(\d)/, '$1 $2')
    .replace(/(\d{4} \d{4} \d{4} \d{4})\d+?$/, '$1')
};

const retirarMascara = (value) => {
  if(!value){
    return "";
  }

  return value
    .replace(/\D+/g, '')
}

export { mascaraTelefone, mascaraCpf, mascaraCep, mascaraCartaoCredito, retirarMascara, mascaraConta, mascaraAgencia }