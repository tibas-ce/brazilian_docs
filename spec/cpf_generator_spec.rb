require "spec_helper"

RSpec.describe BrazilianDocs::CPF::Generator do
  describe ".generate" do
    context "sem formatação" do
      it "gera um CPF válido" do
        cpf = described_class.generate(formatted: false)
        
        expect(cpf).to be_a(String)
        expect(cpf.length).to eq(11)
        expect(cpf).to match(/^\d{11}$/)
        expect(valid_cpf?(cpf)).to be true
      end

      it "gera diferentes CPFs em cada chamada" do
        cpfs = Array.new(5) { described_class.generate(formatted: false) }

        expect(cpfs.uniq.length).to be > 1
      end

      it "gera CPF sem números repetidos" do
        # Testa várias gerações para garantir que não gere números repetidos
        10.times do
          cpf = described_class.generate(formatted: false)
          
          # Garante que qualquer sequência repetida falha
          # Não depende de casos hardcoded
          expect(cpf.chars.uniq.size).to be > 1
        end
      end

      it "retorna um CPF imutável" do
        cpf = described_class.generate(formatted: false)

        expect(cpf.frozen?).to be true

        expect {
          cpf << "123"
        }.to raise_error(FrozenError)
      end
    end

    context "com formatação" do
      it "gera um CPF válido formatado por padrão" do
        cpf = described_class.generate
        
        expect(cpf).to match(/^\d{3}\.\d{3}\.\d{3}-\d{2}$/)
        expect(valid_cpf?(cpf)).to be true
      end

      it "gera um CPF válido formatado quando explicitamente solicitado" do
        cpf = described_class.generate(formatted: true)
        
        expect(cpf).to match(/^\d{3}\.\d{3}\.\d{3}-\d{2}$/)
        expect(valid_cpf?(cpf)).to be true
      end

      it "gera CPFs consistentes entre formato e não formatado" do
        raw = described_class.generate(formatted: false)
        formatted = BrazilianDocs::CPF.format(raw)

        expect(valid_cpf?(formatted)).to be true
      end
    end

    context "validação" do
      it "gera CPFs que passam todas as regras de validação" do
        20.times do
          cpf = described_class.generate(formatted: false)
  
          expect(valid_cpf?(cpf)).to be true
          expect(BrazilianDocs::CPF.new(cpf).formatted).not_to be_nil
        end
      end
    end
  end

  describe ".generate_batch" do
    it "gera vários CPFs" do
      cpfs = described_class.generate_batch(5, formatted: false)
      
      expect(cpfs).to be_an(Array)
      expect(cpfs.length).to eq(5)
      expect(cpfs).to all(match(/^\d{11}$/))
      expect(cpfs).to all(satisfy { |cpf| valid_cpf?(cpf) })
    end

    it "gera CPFs formatados em lote" do
      cpfs = described_class.generate_batch(3, formatted: true)
      
      expect(cpfs.length).to eq(3)
      expect(cpfs).to all(match(/^\d{3}\.\d{3}\.\d{3}-\d{2}$/))
      expect(cpfs).to all(satisfy { |cpf| valid_cpf?(cpf) })
    end

    it "gera CPFs únicos" do
      cpfs = described_class.generate_batch(10, formatted: false)
      
      # Verifica que todos são únicos
      expect(cpfs.uniq.length).to eq(10)
    end

    it "retorna array vazio para quantidade 0" do
      expect(described_class.generate_batch(0)).to eq([])
    end

    it "levanta erro para quantidade negativa" do
      expect {
        described_class.generate_batch(-1)
      }.to raise_error(ArgumentError)
    end

    it "lida com grande geração de lote" do
      cpfs = described_class.generate_batch(100, formatted: false)
      
      expect(cpfs.length).to eq(100)
      expect(cpfs).to all(satisfy { |cpf| valid_cpf?(cpf) })
      expect(cpfs.uniq.length).to eq(100)
    end

    it "levanta erro para quantidade nil" do
      expect {
        described_class.generate_batch(nil)
      }.to raise_error(ArgumentError)
    end

    it "gera 1000 CPFs rapidamente" do
      start = Time.now
      described_class.generate_batch(1000)
      duration = Time.now - start

      expect(duration).to be < 3
    end
  end
end
