# frozen_string_literal: true

# agti: troca o cabeçalho do relatório de auditoria (PDF) pela logo da agti.
# O relatório é um documento, não uma interface interativa; a origem DocuSeal
# continua registrada nos metadados do PDF (Creator) e no texto "Sent using
# DocuSeal" das telas e e-mails, conforme os termos adicionais da licença.
module AgtiAuditTrailLogo
  LOGO_PATH = Rails.root.join('vendor/agti/agti-logo-pdf.png')

  def add_logo(column, _submission = nil)
    return super unless LOGO_PATH.exist?

    # A logo tem proporção 600x475; 44 pt de altura dá cerca de 56 pt de largura.
    column.image(StringIO.new(LOGO_PATH.binread), width: 56, height: 44, position: :float)
  rescue StandardError => e
    Rails.logger.warn("agti audit logo: #{e.class}: #{e.message}")
    super
  end
end

Rails.application.config.to_prepare do
  mod = Submissions::GenerateAuditTrail.singleton_class
  mod.prepend(AgtiAuditTrailLogo) unless mod.ancestors.include?(AgtiAuditTrailLogo)
end
