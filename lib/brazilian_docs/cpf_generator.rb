require "set"
require_relative "base"

module BrazilianDocs
  class CPF
    class Generator
      # Gera um CPF válido.
      #
      # @param formatted [Boolean] define se o CPF deve ser retornado formatado
      # @return [String] CPF válido (imutável)
      #
      # O método:
      # - Gera 9 dígitos base aleatórios
      # - Evita sequências inválidas (ex: 111111111)
      # - Calcula os 2 dígitos verificadores conforme regras oficiais
      # - Retorna o CPF formatado ou apenas números
      # - Garante que o resultado seja imutável (frozen)
      def self.generate(formatted: true)
        loop do
          cpf_numbers = generate_base_numbers

          # Evita CPFs com todos os dígitos iguais (inválidos)
          next if cpf_numbers.uniq.size == 1
  
          # Calcula os dígitos verificadores usando pesos oficiais
          first_digit = BrazilianDocs::Base.calculate_verifier(cpf_numbers, FIRST_WEIGHTS)
          second_digit = BrazilianDocs::Base.calculate_verifier(cpf_numbers + [first_digit], SECOND_WEIGHTS)
  
          complete_cpf = (cpf_numbers + [first_digit, second_digit]).join
  
          # Formata (opcional) e garante imutabilidade
          result = formatted ? CPF.format(complete_cpf) : complete_cpf
          return result.freeze
        end
      end

      # Gera múltiplos CPFs válidos e únicos.
      #
      # @param count [Integer] quantidade de CPFs a serem gerados
      # @param formatted [Boolean] define se os CPFs devem ser formatados
      # @return [Array<String>] lista de CPFs únicos
      #
      # Regras:
      # - Levanta erro para valores inválidos (nil ou negativos)
      # - Retorna array vazio para 0
      # - Garante unicidade usando Set
      def self.generate_batch(count, formatted: true)
        raise ArgumentError if count.nil? || count < 0
        return [] if count == 0

        cpfs = Set.new

        # Gera até atingir a quantidade desejada, garantindo unicidade
        while cpfs.size < count
          cpfs << generate(formatted: formatted)
        end

        cpfs.to_a
      end

      # Gera os 9 primeiros dígitos aleatórios do CPF
      #
      # @return [Array<Integer>]
      def self.generate_base_numbers
        Array.new(9) { rand(0..9) }
      end
    end
  end
end
