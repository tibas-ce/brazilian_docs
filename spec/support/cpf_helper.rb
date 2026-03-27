module CPFHelper
  def valid_cpf?(cpf)
    BrazilianDocs::CPF.valid?(cpf)
  end
end
