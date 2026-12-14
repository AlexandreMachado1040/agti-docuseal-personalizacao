# frozen_string_literal: true

# agti: tamanho padrão de assinatura (cerca de 5 cm de largura).
#
# 1. Modelos: ao salvar, todo campo de assinatura maior que 150 x 28 pt (medidas
#    de uma página A4) é reduzido a esse limite, mantendo o centro horizontal e a
#    base sobre a linha. Campos menores não mudam.
# 2. Relatório de auditoria: as imagens de assinatura passam a ter no máximo
#    150 pt de largura e 40 pt de altura (o padrão do DocuSeal é 200 x 100 pt).
#    O ajuste só vale enquanto o relatório está sendo montado.
# 3. Relatório de auditoria sem a seção "Log de eventos" (decisão da agti em
#    14/12/2026). Os eventos continuam gravados e visíveis no painel do DocuSeal.
module AgtiTamanhoAssinatura
  PAGINA_LARGURA = 595.304
  PAGINA_ALTURA = 841.89
  CAMPO_LARGURA = 150.0 / PAGINA_LARGURA
  CAMPO_ALTURA = 28.0 / PAGINA_ALTURA
  AUDITORIA_LARGURA = 150.0
  AUDITORIA_ALTURA = 40.0

  module_function

  def limitar_campos(template)
    Array(template.fields).each do |field|
      next unless field['type'] == 'signature'

      Array(field['areas']).each do |area|
        w = area['w'].to_f
        h = area['h'].to_f
        next if w <= CAMPO_LARGURA && h <= CAMPO_ALTURA

        novo_w = [w, CAMPO_LARGURA].min
        novo_h = [h, CAMPO_ALTURA].min
        area['x'] = area['x'].to_f + ((w - novo_w) / 2)
        area['y'] = area['y'].to_f + (h - novo_h)
        area['w'] = novo_w
        area['h'] = novo_h
      end
    end
  end

  module Auditoria
    def build_audit_trail(*args, **kwargs)
      Thread.current[:agti_auditoria] = true
      Thread.current[:agti_sem_eventos] = nil
      super
    ensure
      Thread.current[:agti_auditoria] = nil
      Thread.current[:agti_sem_eventos] = nil
    end
  end

  module ImagemComposer
    # No relatório, as assinaturas são as únicas imagens desenhadas com esta margem.
    MARGEM_ASSINATURA = [5, 0, 10, 0].freeze

    def image(file, width: 0, height: 0, style: nil, **props)
      if Thread.current[:agti_auditoria] && props[:margin] == MARGEM_ASSINATURA && width.to_f.positive? && height.to_f.positive?
        escala = [1.0, AUDITORIA_LARGURA / width.to_f, AUDITORIA_ALTURA / height.to_f].min
        width *= escala
        height *= escala
      end
      super
    end

    # O título "Log de eventos" é o último texto do relatório; a tabela que vem
    # depois dele é a lista de eventos. Os dois são omitidos.
    def text(str, *args, **kwargs)
      if Thread.current[:agti_auditoria] && str == I18n.t('event_log')
        Thread.current[:agti_sem_eventos] = true
        return
      end
      super
    end

    def table(*args, **kwargs)
      return if Thread.current[:agti_auditoria] && Thread.current[:agti_sem_eventos]

      super
    end
  end
end

Rails.application.config.to_prepare do
  unless Template.ancestors.include?(AgtiTamanhoAssinatura)
    Template.include(AgtiTamanhoAssinatura)
    Template.before_save { AgtiTamanhoAssinatura.limitar_campos(self) if will_save_change_to_fields? }
  end

  sc = Submissions::GenerateAuditTrail.singleton_class
  sc.prepend(AgtiTamanhoAssinatura::Auditoria) unless sc.ancestors.include?(AgtiTamanhoAssinatura::Auditoria)
  unless HexaPDF::Composer.ancestors.include?(AgtiTamanhoAssinatura::ImagemComposer)
    HexaPDF::Composer.prepend(AgtiTamanhoAssinatura::ImagemComposer)
  end
end
