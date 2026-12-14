# agti-docuseal-personalizacao

Personalização visual do [DocuSeal](https://github.com/docusealco/docuseal) usado pela
agtiConsultorIA em `assinar.agti-consultoria.com.br`.

Este repositório existe para cumprir a **GNU AGPL v3** (seção 13): quem interage com a
versão modificada pela rede tem direito ao código das modificações.

## Base

- DocuSeal **3.4.2** (imagem oficial `docuseal/docuseal:3.4.2`), código-fonte em
  <https://github.com/docusealco/docuseal/tree/3.4.2>.
- Nenhum outro arquivo do DocuSeal foi alterado. Os textos dos e-mails (convite, lembrete, cópia) foram ajustados pelo painel do DocuSeal, não pelo código. Os arquivos abaixo substituem os originais
  de mesmo caminho dentro da imagem, montados como volumes somente leitura.

## Arquivos modificados

| Arquivo | Mudança |
|---|---|
| `app/views/submit_form/_docuseal_logo.html.erb` | Logo da agti no topo da página de assinatura |
| `app/views/start_form/_docuseal_logo.html.erb` | Logo da agti no topo da tela de início e de verificação |
| `app/views/layouts/mailer.html.erb` | Layout dos e-mails com a identidade da agti (logo, cartão, botão, rodapé com dados da empresa) |
| `app/views/submitter_mailer/otp_verification_email.html.erb` | Código de verificação em destaque; mesmo conteúdo do original |
| `config/initializers/agti_audit_trail_logo.rb`, `vendor/agti/agti-logo-pdf.png` | Logo da agti no cabeçalho do relatório de auditoria (PDF) |
| `config/initializers/agti_tamanho_assinatura.rb` | Tamanho padrão das assinaturas (modelos e auditoria) e auditoria sem a seção "Log de eventos" |
| `app/views/shared/_logo.html.erb`, `app/views/shared/_title.html.erb` | Logo da agti no topo do painel e nas telas internas, (a atribuição segue no título da aba, no link do DocuSeal nas Configurações e no "Powered by DocuSeal" das telas de assinatura) |
| `public/agti/tema.css`, `public/agti/fonts/`, `app/views/layouts/_head_tags.html.erb` | Cores, fonte (Poppins) e estilo dos botões da agti, só por CSS |
| `public/agti/icones/` | Ícone da agti na aba do navegador (montado sobre os favicons originais) |
| `app/views/profile/index.html.erb` | Foto do usuário ao lado do título do Perfil, se houver `public/perfil/<id>.jpg` (as fotos não fazem parte deste repositório) |
| `public/agti-logo.svg`, `public/agti-logo.png` | Arquivos da logo (marca registrada da agti; ver abaixo) |

## Atribuição

Conforme os termos adicionais da licença (`LICENSE_ADDITIONAL_TERMS`, seção 7(b) da AGPL),
a atribuição original do DocuSeal ("Powered by DocuSeal" nas telas e a linha de atribuição
nos e-mails) **foi mantida**.

## Licença

O código das telas é distribuído sob a GNU AGPL v3, como o DocuSeal (`LICENSE`), com os
termos adicionais em `LICENSE_ADDITIONAL_TERMS`.

As logos em `public/` são marca da AGTI Consultoria Serviços Tecnológicos Ltda e não são
licenciadas para uso por terceiros.
