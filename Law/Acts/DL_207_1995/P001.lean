import Law.Common
import Law.Prazos.Counting

/-!
# Código do Notariado (DL 207/1995, anexo): books, archive, mentions, justification, protests, deadlines

## Articles formalized
Title I: 21 (binding of books, loose sheets), 31 (destruction of documents), 34 (transfer to other archives).
Title II chapter I: 47 (special mentions), 48 (verification of identity), 49 (representation of legal persons),
54 (land registry mentions), 57 (matrix mentions), 58 (harmony with matrix and registry), 63 (value of the goods),
76 and 77 (notification, hearing and execution of the decision in revalidation).
Title II chapter II: 98 to 101 (escritura de justificação), 121 and 126 (presentation and drawing of protests),
129-B (bank notifications), 137 (deadline for the duties of the cartório), 159 (certificates), 162-B (certificate for the
transfer of the seat of a European public limited company).
Title III: 176 and 177 (refusal of an act: reasons and petition).

## Modelling choices and readings
* Days are day numbers (`Date.toDays`); a period of n days is nominal: the last day is the trigger plus n, the trigger not
  counted. The transfer of an end falling on a closed day (CC 279.º e), CPA 87.º) is in `Law.Prazos` and not applied.
  "Quinze dias" of artigo 177.º n.º 1 are two weeks by artigo 279.º d) of the Código Civil (`Law.Prazos.ccEff`), applied
  through artigo 296.º; every other number of days in this batch is taken as written.
* Periods in years or months use `Law.Prazos.addMonths` (CC 279.º c)). "Decorrido o prazo de 10 anos" and "mais de cinco
  anos" are read as: strictly after the anniversary.
* "Com antecedência não superior a" some months or a year (arts. 54 n.º 5, 57 n.ºs 2 and 3, 63 n.º 2
  and 98 n.º 2) is counted back from the act, with `Law.Prazos.mesesAntes`: from the corresponding
  day, or the end of a shorter month. A document valid for a period (arts. 49 and 54 n.º 6) and a
  change «não ocorrida há mais de seis meses» (art. 48 n.º 2) are counted from the document or from
  the change.
* Hours (artigos 159.º n.º 2 and 176.º) are counted in continuous hours from the time of the request. Day-based reading
  of the 48 hours of artigo 176.º is compared in `leituras176`.
* Facts left to judgment (the notary may ask for other documents, justification comprovada, urgency comprovada, a
  calamity recognised by despacho) are `Bool` inputs.
* Art. 21 n.º 1 applies to books not formed of loose sheets; n.º 2 is the exception for the two kinds of book it names.
* Art. 48 n.º 1 b): "se tiverem sido emitidos pela autoridade competente de um dos países da União Europeia" is applied to
  the three documents named in that alínea. "Dois abonadores" is read as at least two.
* Art. 49 n.º 2: "renovada anualmente" is read as: the declaration must be at most one year old at the act.
* Art. 57 n.º 3: the one-year limit is applied to the duplicate with receipt, the other document emanating from the
  finance office having no stated limit.
* Art. 63 n.º 2: the six months are applied to every document that proves the value.
* Art. 98 n.º 4 (commercial register): the documents "referenciados no número anterior" are read as required in every
  commercial justification (the text of n.º 4 does not condition them on the trato sucessivo), with the exception of the
  impossibility affirmed in n.º 3. The three-month validity of n.º 2 is stated only for the certidões of n.º 1, so
  none is applied to the certidão de teor da matrícula.
* Art. 101: n.º 3 (certidão for the purpose of challenge, with express mention) is read as an exception to both n.º 2 and
  n.º 4. N.º 2's "decorridos 30 dias" is read as: strictly after publication plus 30 days.
* Art. 121: the dates on which a bill can be presented for acceptance or payment come from the Lei Uniforme and are
  inputs. The hour limit ("uma hora antes do termo do último período regulamentar de serviço") is applied on the last
  day of the period. Alínea e) has no deadline in the text.
* Art. 126 n.º 1: "decorridos cinco dias sobre a expedição" means from the sixth day after dispatch; "até ao 10.º dia a
  contar da apresentação" means up to the presentation plus ten days.
* Art. 162-B: the three days of n.º 3 run from the request; those of n.º 5 are read as running from the justification.
  Nothing limits the number of new dates.
* Art. 137: the text does not say what starts the three days, so the start is an input.

## Findings
None claimed. See `janela126_vazia` for an interaction that is only a consequence of long delays in dispatch.

## Left out
Art. 21 n.º 3 line limits of the Stamp Duty regulation (a `Bool` input), the content of CC 1424.º-A, the contents of the
bank letters (art. 124.º n.º 2), the Lei Uniforme rules that fix the dates used by art. 121.º, art. 47 n.º 1 c) and d)
(revoked), art. 99 n.ºs 5 and 9 (references to procedural law and to the challenge of a refusal), art. 162-B n.º 1 (scope).
-/

namespace Law.Acts.DL_207_1995.P001

open Law.Prazos (addMonths ccEff addC mesesAntes)

/-- A day number, as given by `Date.toDays`. -/
abbrev Dia := Nat

/-- A document issued on `emissao` is at most `m` months old on the day of the act `acto`, the
months counted from the issue. -/
def emitidoAte (emissao acto : Date) (m : Nat) : Bool :=
  emissao.toDays ≤ acto.toDays && acto.toDays ≤ (addMonths emissao m).toDays

/-- Source: DL 47344/1966 [anexo] art. 279 c) (vigor 1900-01-01), counted back. The document was
issued «com antecedência não superior a» `m` months in relation to the act. -/
def dentroDaAntecedencia (emissao acto : Date) (m : Nat) : Bool :=
  (mesesAntes acto m).toDays ≤ emissao.toDays && emissao.toDays ≤ acto.toDays

/-- `hoje` is strictly after the anniversary of `data` by `anos` years (the period has "decorrido"). -/
def decorridoAnos (data hoje : Date) (anos : Nat) : Bool :=
  (addMonths data (12 * anos)).toDays < hoje.toDays

/-! ## Artigo 21.º: binding of books -/

/-- Kinds of book that matter for artigo 21.º. -/
inductive TipoLivro
  | notas
  /-- The book of artigo 7.º n.º 1 e). -/
  | livroArt7n1e
  | outro
  deriving DecidableEq, Repr

/-- A book of the cartório, as regards binding. -/
structure Livro where
  tipo : TipoLivro
  /-- Formed by fascículos or loose sheets. -/
  folhasSoltas : Bool
  encadernadoAntesDeUso : Bool
  encadernadoDepoisDeUso : Bool
  /-- Number of sheets of the volume in which the used sheets are bound. -/
  folhasDoVolume : Nat

/-- Source: DL 207/1995 [anexo] art. 21 n.º 2 (vigor 1998-12-02). Only the books of notes and the book of artigo 7.º n.º 1 e)
may be formed of fascículos or loose sheets. -/
def admiteFolhasSoltas : TipoLivro → Bool
  | .outro => false
  | _ => true

/-- Source: DL 207/1995 [anexo] art. 21 n.ºs 1 and 2 (vigor 1998-12-02). A book must be bound before use (n.º 1); the
exception is a book of the two kinds of n.º 2 formed of loose sheets, which must be bound after use in a volume of at most
150 sheets. -/
def encadernacaoConforme (l : Livro) : Bool :=
  if l.folhasSoltas then
    admiteFolhasSoltas l.tipo && l.encadernadoDepoisDeUso && l.folhasDoVolume ≤ 150
  else l.encadernadoAntesDeUso

/-- Source: DL 207/1995 [anexo] art. 21 n.º 3 (vigor 1998-12-02). In a book of loose sheets the acts may be written on
paper without lines, with margin, observing the Stamp Duty rules on the number of lines (`linhasConformesSelo`, an input). -/
def papelSemPautaPermitido (l : Livro) (marginado linhasConformesSelo : Bool) : Bool :=
  l.folhasSoltas && marginado && linhasConformesSelo

/-- Source: DL 207/1995 [anexo] art. 21 n.º 4 (vigor 1998-12-02). The book of notes for public wills and revocation deeds,
if formed of loose sheets, must be bound inside the premises of the cartório, preserving confidentiality. -/
def encadernacaoTestamentosConforme (paraTestamentosERevogacoes : Bool) (l : Livro)
    (nasInstalacoesDoCartorio confidencialidadePreservada : Bool) : Bool :=
  !(paraTestamentosERevogacoes && l.folhasSoltas) || (nasInstalacoesDoCartorio && confidencialidadePreservada)

/-- Source: DL 207/1995 [anexo] art. 21 n.º 5 (vigor 1998-12-02). A book of notes for various deeds formed of loose sheets
is allowed in respect of two volumes split under artigo 10.º n.º 2, one of which is for external service. -/
def folhasSoltasEscriturasDiversasPermitido (paraEscriturasDiversas : Bool) (l : Livro)
    (desdobradoNosTermosArt10n2 : Bool) (volumes : Nat) (umParaServicoExterno : Bool) : Bool :=
  !(paraEscriturasDiversas && l.folhasSoltas) || (desdobradoNosTermosArt10n2 && volumes == 2 && umParaServicoExterno)

/-- Source: DL 207/1995 [anexo] art. 21 n.º 6 (vigor 1998-12-02). Books other than those of the previous numbers may be
processed by computer by despacho of the director-geral dos Registos e do Notariado. -/
def tratamentoInformaticoOutrosLivros (tipo : TipoLivro) (despachoDoDirectorGeral : Bool) : Bool :=
  tipo == .outro && despachoDoDirectorGeral

/-- A book that is not of the two kinds of n.º 2 is never conforming when formed of loose sheets. -/
theorem outro_folhasSoltas_nunca_conforme (l : Livro) (h1 : l.tipo = .outro) (h2 : l.folhasSoltas = true) :
    encadernacaoConforme l = false := by
  simp [encadernacaoConforme, admiteFolhasSoltas, h1, h2]

/-! ## Artigo 31.º: destruction of documents -/

/-- Documents and books that may be destroyed. -/
inductive DocumentoDestruivel
  /-- N.º 1: books of accounts of receipts and expenses, their bundles of documents, and the registers of accounts of
  emoluments and stamp duty. -/
  | livrosContasEMacos
  | recibosRegistoNotificacoesEProtestos
  | duplicadosParticipacoesDeActos
  | duplicadosGuiasFolhasMapasENotas
  | duplicadosCorrespondenciaExpedida
  | correspondenciaRecebida
  | cadernetasDeContasDeActos
  | cadernetasDePreparos
  | matrizesDeVerbetesEstatisticos
  deriving DecidableEq, Repr

/-- Source: DL 207/1995 [anexo] art. 31 n.ºs 1 and 2 (vigor 1900-01-01). Years that must pass: 10 for the books of accounts
and their documents (from the last entry), more than 5 for the items of n.º 2 a) to h). -/
def anosParaDestruir : DocumentoDestruivel → Nat
  | .livrosContasEMacos => 10
  | _ => 5

/-- Source: DL 207/1995 [anexo] art. 31 n.ºs 1 to 3 (vigor 1900-01-01). May be destroyed when the years have passed since
`dataReferencia` (date of the last entry for n.º 1; date of the document for n.º 2, which the text does not say), and the
item was inspected and previously identified in an "auto" according to its nature (n.º 3). -/
def podeDestruir (doc : DocumentoDestruivel) (dataReferencia hoje : Date)
    (objectoDeInspeccao identificadoEmAuto : Bool) : Bool :=
  decorridoAnos dataReferencia hoje (anosParaDestruir doc) && objectoDeInspeccao && identificadoEmAuto

/-! ## Artigo 34.º: transfer to other archives -/

/-- Source: DL 207/1995 [anexo] art. 34 n.ºs 1 and 4 (vigor 1900-01-01). Minimum years of stay in the cartório: 30 (n.º 1),
or the period set by the DGRN, extended or reduced, but never below 10 (n.º 4). -/
def permanenciaMinimaAnos (fixadoPelaDGRN : Option Nat) : Nat :=
  match fixadoPelaDGRN with
  | none => 30
  | some a => max a 10

/-- Source: DL 207/1995 [anexo] art. 34 n.ºs 1, 2 and 4 (vigor 1900-01-01). Books and documents may be transferred to the
Arquivos Nacionais/Torre do Tombo, state libraries and district archives, under the applicable legal provisions
(`nosTermosLegais`), once the stay has elapsed, counted from conclusion or inventory (`inicio`). -/
def podeTransferir (inicio hoje : Date) (fixadoPelaDGRN : Option Nat) (nosTermosLegais : Bool) : Bool :=
  decorridoAnos inicio hoje (permanenciaMinimaAnos fixadoPelaDGRN) && nosTermosLegais

/-- Source: DL 207/1995 [anexo] art. 34 n.º 3 (vigor 1900-01-01). The transfer is made every five years: `ano` is a year of
transfer when it is a positive multiple of five after the year of the previous one. -/
def anoDeTransferencia (anoDaAnterior ano : Nat) : Bool :=
  anoDaAnterior < ano && (ano - anoDaAnterior) % 5 == 0

/-- Whatever the DGRN fixes, the stay is never shorter than 10 years. -/
theorem permanencia_minima_ge_10 (a : Option Nat) : 10 ≤ permanenciaMinimaAnos a := by
  cases a <;> simp [permanenciaMinimaAnos] <;> omega

/-! ## Artigo 47.º: special mentions -/

/-- Means of payment of artigo 47.º n.º 6. -/
inductive MeioPagamento
  | numerario
  | cheque
  /-- Transfer of funds; the flag says whether payer or payee does not use a payment account (n.º 6 c) ii)). -/
  | transferencia (semContaDePagamento : Bool)
  | outro
  deriving DecidableEq, Repr

/-- When the payment occurs relative to the act. -/
inductive MomentoPagamento
  | antes
  | noActo
  | depois
  deriving DecidableEq, Repr

/-- Facts about the instrument that determine which mentions are due. -/
structure Instrumento47 where
  destinadoAActosSujeitosARegisto : Bool
  /-- The person to whom the act concerns is married (for habilitação: the author of the inheritance or an habilitando;
  for procuração: the principal). -/
  pessoaCasada : Bool
  escrituraDeHabilitacao : Bool
  procuracaoComPoderesParaActosSujeitosARegisto : Bool
  /-- Registo comercial obrigatório not promoted by the notary in the use of a legal competence. -/
  registoComercialObrigatorioNaoPromovidoPeloNotario : Bool
  /-- Constitution of EIRL or of a legal person, or alteration of statutes changing firma, denominação or objecto. -/
  constituicaoOuAlteracaoDeFirmaDenominacaoOuObjecto : Bool
  testamentoPublicoRevogacaoOuAprovacaoDeCerrado : Bool
  envolveQuantiaPaga : Bool
  momento : MomentoPagamento
  meio : MeioPagamento

/-- What the text of the instrument mentions. -/
structure Mencoes47 where
  nomeConjugeERegimeDeBens : Bool
  advertenciaRegistoTresMeses : Bool
  certificadoAdmissibilidadeComData : Bool
  dataNascimentoEPaisDoTestador : Bool
  momentoDoPagamento : Bool
  meioDePagamento : Bool
  moeda : Bool
  numeroDoChequeEEntidadeSacada : Bool
  contasENumerosEPrestadoresDeServicosDePagamento : Bool
  identificadorUnicoOuInstrumentoDePagamentoEEmitente : Bool

/-- Mentions that may be missing. -/
inductive Falta47
  | conjuge | advertenciaRegisto | certificado | testador | momento | meio | moeda | cheque | contas | identificador
  deriving DecidableEq, Repr

/-- Source: DL 207/1995 [anexo] art. 47 n.ºs 1 to 6 (vigor 2017-11-19). Mentions that are required and missing. Spouse and
property regime (n.º 1 a), extended to habilitação and to procurações with powers for registrable acts by n.º 2); warning of
three months for registration (n.º 1 b)); certificate of admissibility with date (n.º 3); birth date and parents of the
testator (n.º 4); moment and means of payment in instruments for registrable acts (n.º 5); detail of the means when the
payment occurs before or at the act (n.º 6). -/
def faltas47 (i : Instrumento47) (m : Mencoes47) : List Falta47 :=
  let n6 := i.destinadoAActosSujeitosARegisto && i.envolveQuantiaPaga && i.momento != .depois
  let transf := match i.meio with | .transferencia _ => true | _ => false
  let semConta := match i.meio with | .transferencia s => s | _ => false
  (if i.pessoaCasada && (i.destinadoAActosSujeitosARegisto || i.escrituraDeHabilitacao ||
        i.procuracaoComPoderesParaActosSujeitosARegisto) && !m.nomeConjugeERegimeDeBens then [Falta47.conjuge] else []) ++
  (if i.destinadoAActosSujeitosARegisto && i.registoComercialObrigatorioNaoPromovidoPeloNotario &&
        !m.advertenciaRegistoTresMeses then [Falta47.advertenciaRegisto] else []) ++
  (if i.constituicaoOuAlteracaoDeFirmaDenominacaoOuObjecto && !m.certificadoAdmissibilidadeComData
        then [Falta47.certificado] else []) ++
  (if i.testamentoPublicoRevogacaoOuAprovacaoDeCerrado && !m.dataNascimentoEPaisDoTestador
        then [Falta47.testador] else []) ++
  (if i.destinadoAActosSujeitosARegisto && i.envolveQuantiaPaga && !m.momentoDoPagamento then [Falta47.momento] else []) ++
  (if i.destinadoAActosSujeitosARegisto && i.envolveQuantiaPaga && !m.meioDePagamento then [Falta47.meio] else []) ++
  (if n6 && i.meio == .numerario && !m.moeda then [Falta47.moeda] else []) ++
  (if n6 && i.meio == .cheque && !m.numeroDoChequeEEntidadeSacada then [Falta47.cheque] else []) ++
  (if n6 && transf && !semConta && !m.contasENumerosEPrestadoresDeServicosDePagamento then [Falta47.contas] else []) ++
  (if n6 && transf && semConta && !m.identificadorUnicoOuInstrumentoDePagamentoEEmitente
        then [Falta47.identificador] else [])

/-- Source: DL 207/1995 [anexo] art. 47 n.ºs 1 to 6 (vigor 2017-11-19). The instrument has every mention that is required. -/
def mencoes47Conformes (i : Instrumento47) (m : Mencoes47) : Bool := (faltas47 i m).isEmpty

/-! ## Artigo 48.º: verification of identity -/

/-- An identification document of an outorgante. -/
structure Documento where
  /-- Issued by the competent authority of a country of the European Union. -/
  emitidoPorPaisDaUE : Bool
  prazoDeValidadeExpirado : Bool
  /-- Data that do not coincide with the elements given by the interested party, other than residence and marital status. -/
  divergeEmOutroDado : Bool
  divergeNaResidencia : Bool
  divergeNoEstadoCivil : Bool
  /-- Date of the change of marital status proved by a document, if one is shown. -/
  alteracaoEstadoCivilComprovadaEm : Option Date

/-- Source: DL 207/1995 [anexo] art. 48 n.º 2 (vigor 1900-01-01). A document is not accepted if its data do not coincide
with those given or if it has expired; a change of residence is admitted, and one of marital status if a document proves a
change that did not occur more than six months before. -/
def documentoAceitavel (hoje : Date) (d : Documento) : Bool :=
  !d.prazoDeValidadeExpirado && !d.divergeEmOutroDado &&
    (!d.divergeNoEstadoCivil ||
      match d.alteracaoEstadoCivilComprovadaEm with
      | none => false
      | some a => emitidoAte a hoje 6)

/-- The direct means of alínea a) to c). -/
inductive Direta
  | conhecimentoPessoalDoNotario
  /-- Bilhete de identidade, equivalent document or driving licence. -/
  | bilheteEquivalenteOuCartaDeConducao (d : Documento)
  | passaporte (d : Documento)

/-- Source: DL 207/1995 [anexo] art. 48 n.º 1 a) to c) (vigor 1900-01-01). The direct means is valid: personal knowledge of
the notary; identity card, equivalent document or driving licence issued in an EU country; passport; the documents being
acceptable under n.º 2. -/
def Direta.valida (hoje : Date) : Direta → Bool
  | .conhecimentoPessoalDoNotario => true
  | .bilheteEquivalenteOuCartaDeConducao d => d.emitidoPorPaisDaUE && documentoAceitavel hoje d
  | .passaporte d => documentoAceitavel hoje d

/-- The ways of verifying identity. -/
inductive Meio48
  | directo (m : Direta)
  /-- Two abonadores, each identified by a direct means; `consignaMeioUsado` says that the instrument states which means
  of identification was used. -/
  | abonadores (lista : List Direta) (consignaMeioUsado : Bool)

/-- Source: DL 207/1995 [anexo] art. 48 n.ºs 1 and 4 (vigor 1900-01-01). Identity is verified by a direct means or by the
declaration of two abonadores whose identity the notary verified by a direct means, stating which was used; witnesses of
the instrument may be abonadores (n.º 4), so the quality of the abonador is not asked. -/
def identidadeVerificada (hoje : Date) : Meio48 → Bool
  | .directo m => m.valida hoje
  | .abonadores l c => 2 ≤ l.length && l.all (·.valida hoje) && c

/-- Source: DL 207/1995 [anexo] art. 48 n.º 3 (vigor 1900-01-01). The act mentions, for each outorgante, the number and date
of the documents shown and the issuing service. -/
def mencoesDeIdentificacaoCompletas (numero data servicoEmitente : Bool) : Bool := numero && data && servicoEmitente

/-! ## Artigo 49.º: representation of legal persons and companies -/

/-- Evidence of the capacity of a representative of a legal person subject to registration. -/
structure ProvaRepresentacao where
  /-- Issue date of the certidão do registo comercial, if one is shown. -/
  certidaoEmitidaEm : Option Date
  /-- The notary asked for other documents and they were shown (true if none was asked). -/
  outrosDocumentosExigidosApresentados : Bool
  representantesEPoderesInalterados : Bool
  /-- Date of the declaration by all members of the gerência or administração, if there is one. -/
  declaracaoDeTodosOsMembrosDe : Option Date
  /-- The declaration is stated in the instrument or filed at the cartório in an authentic or authenticated document. -/
  declaracaoConsignadaOuArquivada : Bool
  conhecimentoPessoalDoNotario : Bool
  /-- The notary mentions expressly the personal knowledge in the text of the document. -/
  mencionadoNoTexto : Bool

/-- Source: DL 207/1995 [anexo] art. 49 n.ºs 1 to 3 (vigor 1900-01-01). The capacity and powers are proved by a certidão do
registo comercial valid for one year (n.º 1); an expired certidão is accepted if representatives and powers are unchanged
and a declaration of all the members of the management, at most one year old, is stated or filed (n.º 2); or the notary may
dispense documentary proof when personally aware, mentioning it (n.º 3). -/
def representacaoProvada (hoje : Date) (p : ProvaRepresentacao) : Bool :=
  (p.conhecimentoPessoalDoNotario && p.mencionadoNoTexto) ||
  (match p.certidaoEmitidaEm with
   | none => false
   | some e =>
     p.outrosDocumentosExigidosApresentados &&
       (emitidoAte e hoje 12 ||
         (e.toDays ≤ hoje.toDays && p.representantesEPoderesInalterados && p.declaracaoConsignadaOuArquivada &&
           match p.declaracaoDeTodosOsMembrosDe with
           | none => false
           | some d => emitidoAte d hoje 12)))

/-! ## Artigo 54.º: land registry mentions -/

/-- Kind of act over a property that n.ºs 2 and 3 cover. -/
inductive ActoSobrePredio
  | partilha
  | transmissao
  | constituicaoDeEncargos
  deriving DecidableEq, Repr

/-- Facts about an instrument relating to a property. -/
structure Instrumento54 where
  respeitaAFactosSujeitosARegisto : Bool
  /-- Numbers of the descriptions in the conservatória, or declaration that the properties are not described. -/
  mencionaDescricoesOuNaoDescricao : Bool
  /-- Act that shares or transmits rights over properties or creates encumbrances, if it is one. -/
  acto : Option ActoSobrePredio
  referenciaInscricaoDoAutorOuDoAlienante : Bool
  referenciaDeclaracaoDoArt1424An2CC : Bool
  /-- The situation excused by artigo 1424.º-A n.º 3 of the Código Civil (content not in this act). -/
  dispensaDoArt1424An3CC : Bool
  /-- N.º 4 a): the author of the transmission or encumbrance acquired the goods on the same day. -/
  adquiriuOsBensNoMesmoDia : Bool
  conhecimentoPessoalDoNotario : Bool
  conhecimentoPessoalMencionado : Bool
  /-- N.º 4 b): urgency duly proved. -/
  urgenciaComprovada : Bool
  perigoDeVidaDosOutorgantes : Bool
  extravioOuInutilizacaoDoRegistoPorCalamidade : Bool
  calamidadeReconhecidaPorDespachoDoMinistroDaJustica : Bool

/-- Source: DL 207/1995 [anexo] art. 54 n.º 4 (vigor 2022-04-10). N.º 2 does not apply to transmissions or encumbrances by
someone who acquired the goods on the same day, with the personal knowledge of the notary expressly mentioned; nor in
duly proved urgency caused by danger to the life of the outorgantes or by loss or destruction of the register by fire,
flood or other calamity recognised by despacho of the Minister of Justice. -/
def dispensaN2 (i : Instrumento54) : Bool :=
  ((i.acto == some .transmissao || i.acto == some .constituicaoDeEncargos) && i.adquiriuOsBensNoMesmoDia &&
      i.conhecimentoPessoalDoNotario && i.conhecimentoPessoalMencionado) ||
  (i.urgenciaComprovada && (i.perigoDeVidaDosOutorgantes ||
      (i.extravioOuInutilizacaoDoRegistoPorCalamidade && i.calamidadeReconhecidaPorDespachoDoMinistroDaJustica)))

/-- Source: DL 207/1995 [anexo] art. 54 n.ºs 1 to 4 (vigor 2022-04-10). The instrument may be drawn: it mentions the
descriptions (n.º 1); if it shares or transmits rights over properties or creates encumbrances, it refers to the
inscription of the rights (n.º 2, unless n.º 4 dispenses it) and to the declaration of artigo 1424.º-A n.º 2 of the Código
Civil (n.º 3, "sem prejuízo" of n.º 3 of that article). -/
def podeLavrar54 (i : Instrumento54) : Bool :=
  (!i.respeitaAFactosSujeitosARegisto || i.mencionaDescricoesOuNaoDescricao) &&
  (i.acto.isNone ||
    ((i.referenciaInscricaoDoAutorOuDoAlienante || dispensaN2 i) &&
      (i.referenciaDeclaracaoDoArt1424An2CC || i.dispensaDoArt1424An3CC)))

/-- Proofs of the descriptions and inscriptions. -/
inductive ProvaDescricao
  | certidaoDeTeor (emitidaEm : Date)
  /-- Caderneta predial, updated; usable only for a property in a concelho where registo obrigatório was in force. -/
  | cadernetaPredial (actualizada concelhoComRegistoObrigatorio : Bool)

/-- The numbers of the descriptions and the references to the inscriptions are proved by a
certidão de teor issued at most one year before, or by an updated caderneta predial for a property
in a concelho where registo obrigatório was in force.

Source: DL 207/1995 [anexo] art. 54 n.º 5 (vigor 2022-04-10); DL 47344/1966 [anexo] art. 279 c)
(vigor 1900-01-01), counted back. -/
def provaDescricaoValida (acto : Date) : ProvaDescricao → Bool
  | .certidaoDeTeor e => dentroDaAntecedencia e acto 12
  | .cadernetaPredial a c => a && c

/-- Act of 29 February 2028: the year before starts on 28 February 2027. -/
example :
    provaDescricaoValida ⟨2028, 2, 29⟩ (.certidaoDeTeor ⟨2027, 2, 28⟩) = true ∧
    provaDescricaoValida ⟨2028, 2, 29⟩ (.certidaoDeTeor ⟨2027, 2, 27⟩) = false := by decide

/-- Source: DL 207/1995 [anexo] art. 54 n.º 6 (vigor 2022-04-10). The absence of description is proved by a certidão valid for
three months. -/
def provaNaoDescricaoValida (emitidaEm acto : Date) : Bool := emitidoAte emitidaEm acto 3

/-! ## Artigo 57.º: matrix mentions -/

/-- Source: DL 207/1995 [anexo] art. 57 n.º 1 (vigor 1999-10-25). An instrument that describes rustic, urban or mixed
properties gives the matrix inscription number or, if the property is omitted from the matrix, declares that the
participation for inscription was presented at the finance office, when due. -/
def mencaoMatrizConforme (descrevePredios inscritoNaMatriz indicaONumero participacaoDevida declaraParticipacao : Bool) : Bool :=
  !descrevePredios ||
    (if inscritoNaMatriz then indicaONumero else !participacaoDevida || declaraParticipacao)

/-- Proofs of the matrix article. -/
inductive ProvaMatriz
  | cadernetaPredial (actualizada : Bool)
  | certidaoDeTeor (emitidaEm : Date)

/-- The matrix articles are proved by an updated caderneta predial or by a certidão de teor of the
matrix inscription issued at most one year before.

Source: DL 207/1995 [anexo] art. 57 n.º 2 (vigor 1999-10-25); DL 47344/1966 [anexo] art. 279 c)
(vigor 1900-01-01), counted back. -/
def provaArtigoMatricialValida (acto : Date) : ProvaMatriz → Bool
  | .cadernetaPredial a => a
  | .certidaoDeTeor e => dentroDaAntecedencia e acto 12

/-- The same year as in art. 54 n.º 5. -/
example :
    provaArtigoMatricialValida ⟨2028, 2, 29⟩ (.certidaoDeTeor ⟨2027, 2, 28⟩) = true ∧
    provaArtigoMatricialValida ⟨2028, 2, 29⟩ (.certidaoDeTeor ⟨2027, 2, 27⟩) = false := by decide

/-- Proofs of the participation. -/
inductive ProvaParticipacao
  /-- Duplicate with the receipt of the finance office, issued on that date. -/
  | duplicadoComRecibo (emitidoEm : Date)
  /-- Other document emanating from the finance office, authenticated with the white seal. -/
  | outroDocumento (autenticadoComSeloBranco : Bool)

/-- The participation is proved by the duplicate with the receipt, at most one year before, or by
another document of the finance office authenticated with the white seal.

Source: DL 207/1995 [anexo] art. 57 n.º 3 (vigor 1999-10-25); DL 47344/1966 [anexo] art. 279 c)
(vigor 1900-01-01), counted back. -/
def provaParticipacaoValida (acto : Date) : ProvaParticipacao → Bool
  | .duplicadoComRecibo e => dentroDaAntecedencia e acto 12
  | .outroDocumento s => s

/-- The same year as in art. 54 n.º 5. -/
example :
    provaParticipacaoValida ⟨2028, 2, 29⟩ (.duplicadoComRecibo ⟨2027, 2, 28⟩) = true ∧
    provaParticipacaoValida ⟨2028, 2, 29⟩ (.duplicadoComRecibo ⟨2027, 2, 27⟩) = false := by decide

/-! ## Artigo 58.º: harmony with matrix and registry -/

/-- Kinds of property for the area tolerance of n.º 3. -/
inductive TipoPredio
  | rusticoSemCadastroGeometrico
  | rusticoComCadastroGeometrico
  /-- Urban property or land for construction. -/
  | urbanoOuTerrenoParaConstrucao
  deriving DecidableEq, Repr

/-- Elements of the identification to harmonise. -/
inductive Elemento
  | localizacao | area | artigoMatricial
  deriving DecidableEq, Repr

/-- Source: DL 207/1995 [anexo] art. 58 n.º 1 (vigor 2008-07-21). Elements to harmonise with the matrix: location, area and
article for rustic properties with cadastre geométrico; area and article for rustic properties elsewhere and for urban
properties. -/
def elementosAHarmonizarComAMatriz : TipoPredio → List Elemento
  | .rusticoComCadastroGeometrico => [.localizacao, .area, .artigoMatricial]
  | _ => [.area, .artigoMatricial]

/-- Source: DL 207/1995 [anexo] art. 58 n.º 2 (vigor 2008-07-21). The identification must also agree with the description,
unless the interested parties clarify that the divergence results from a later change or a simple measurement error. -/
def harmoniaComDescricao (concorda esclareceAlteracaoSuperveniente esclareceErroDeMedicao : Bool) : Bool :=
  concorda || esclareceAlteracaoSuperveniente || esclareceErroDeMedicao

/-- Tolerance of n.º 3 in thousandths of the larger area: 20 %, 5 % and 10 %. -/
def tolerancia58Milesimos : TipoPredio → Nat
  | .rusticoSemCadastroGeometrico => 200
  | .rusticoComCadastroGeometrico => 50
  | .urbanoOuTerrenoParaConstrucao => 100

/-- Source: DL 207/1995 [anexo] art. 58 n.º 3 (vigor 2008-07-21). Harmonisation of area between the description (or, for a
property not described, the title) and the matrix is dispensed if the difference does not exceed, relative to the larger
area, 20 % (rustic without cadastre), 5 % (rustic with cadastre) or 10 % (urban or land for construction). -/
def dispensaHarmonizacaoDeArea (t : TipoPredio) (areaDescricaoOuTitulo areaMatriz : Nat) : Bool :=
  (if areaDescricaoOuTitulo ≤ areaMatriz then areaMatriz - areaDescricaoOuTitulo else areaDescricaoOuTitulo - areaMatriz) *
      1000 ≤ max areaDescricaoOuTitulo areaMatriz * tolerancia58Milesimos t

/-- The dispensation does not depend on which of the two areas is the larger. -/
theorem dispensa_simetrica (t : TipoPredio) (a b : Nat) :
    dispensaHarmonizacaoDeArea t a b = dispensaHarmonizacaoDeArea t b a := by
  simp only [dispensaHarmonizacaoDeArea, Nat.max_comm a b]
  by_cases h : a ≤ b <;> by_cases h' : b ≤ a <;> simp [h, h'] <;> omega

/-- The tolerances are nested: what is dispensed for a property with cadastre is dispensed for every other kind. -/
theorem dispensa_aninhada (a b : Nat) :
    (dispensaHarmonizacaoDeArea .rusticoComCadastroGeometrico a b = true →
      dispensaHarmonizacaoDeArea .urbanoOuTerrenoParaConstrucao a b = true) ∧
    (dispensaHarmonizacaoDeArea .urbanoOuTerrenoParaConstrucao a b = true →
      dispensaHarmonizacaoDeArea .rusticoSemCadastroGeometrico a b = true) := by
  simp only [dispensaHarmonizacaoDeArea, tolerancia58Milesimos, decide_eq_true_eq]
  constructor <;> intro h <;> omega

/-! ## Artigo 63.º: value of the goods -/

/-- Source: DL 207/1995 [anexo] art. 63 n.º 1 (vigor 1900-01-01). An act subject to land registration indicates the value of
each property, undivided share or right, and also the global value of the goods when it determines the value of the act. -/
def valoresIndicados (sujeitoARegistoPredial indicaValorDeCada valorGlobalDeterminaOValorDoActo indicaValorGlobal : Bool) : Bool :=
  !sujeitoARegistoPredial ||
    (indicaValorDeCada && (!valorGlobalDeterminaOValorDoActo || indicaValorGlobal))

/-- Source: DL 207/1995 [anexo] art. 63 n.º 2 (vigor 1900-01-01). A value not based on a simple declaration of the parties or
an official publication is proved by documents, an updated registry title or a caderneta predial endorsed by the finance
office, issued at most six months before, and the instrument mentions the patrimonial value shown in the document. -/
def valorComprovado (acto : Date) (baseadoEmDeclaracaoOuPublicacaoOficial : Bool) (documentoEmitidoEm : Option Date)
    (mencionaValorPatrimonial : Bool) : Bool :=
  baseadoEmDeclaracaoOuPublicacaoOficial ||
    (match documentoEmitidoEm with
     | none => false
     | some e => dentroDaAntecedencia e acto 6 && mencionaValorPatrimonial)

/-- Act on 31 August: the document may be of 28 February, not of the 27th. -/
example :
    valorComprovado ⟨2026, 8, 31⟩ false (some ⟨2026, 2, 28⟩) true = true ∧
    valorComprovado ⟨2026, 8, 31⟩ false (some ⟨2026, 2, 27⟩) true = false := by decide

/-! ## Artigos 76.º and 77.º: revalidation -/

/-- Source: DL 207/1995 [anexo] art. 76 n.º 1 (vigor 2002-01-01). Last day for the interested party notified on `notificacao`
to oppose and offer evidence: ten days. -/
def fimPrazoOposicao (notificacao : Dia) : Dia := notificacao + 10

/-- Next step of the notary after the notification. -/
inductive Passo76
  | decideDeImediato
  | inquireTestemunhasEDecide
  /-- Evidence insufficient and no witness evidence offered: the text gives no step. -/
  | semRegra
  deriving DecidableEq, Repr

/-- Source: DL 207/1995 [anexo] art. 76 n.ºs 2 and 3 (vigor 2002-01-01). The notary decides at once if the evidence is
sufficient; if not and witness evidence is offered, hears the witnesses, whose statements are written down, and then decides. -/
def passo76 (provaSuficiente provaTestemunhalIndicada : Bool) : Passo76 :=
  if provaSuficiente then .decideDeImediato
  else if provaTestemunhalIndicada then .inquireTestemunhasEDecide
  else .semRegra

/-- Source: DL 207/1995 [anexo] art. 77 n.ºs 1 and 2 (vigor 2002-01-01). Execution of the decision is stayed for ten days after
its notification, during which either party may appeal; if no appeal was brought in that period the notary executes the
decision and records it in the revalidated act. `recurso` is the day of the appeal, if any. -/
def devePassarAExecucao (notificacaoDaDecisao hoje : Dia) (recurso : Option Dia) : Bool :=
  notificacaoDaDecisao + 10 < hoje &&
    match recurso with
    | none => true
    | some r => notificacaoDaDecisao + 10 < r

/-! ## Artigos 98.º to 101.º: escritura de justificação -/

/-- Purpose of the justification. -/
inductive FimJustificacao
  | registoPredial
  | registoComercial
  deriving DecidableEq, Repr

/-- A certidão (or its replacement by title and caderneta) with its date. -/
structure Certidao where
  data : Date
  /-- Shown through the registry title and caderneta predial (replacing a certidão de teor) instead of the certidão. -/
  porTituloECaderneta : Bool
  /-- It is a certidão de teor (and not the certificate of omission). -/
  deTeor : Bool

/-- Source: DL 207/1995 [anexo] art. 98 n.º 2 (vigor 1900-01-01). A certidão is issued at most three months before; a
certidão de teor may be replaced by the title and the caderneta predial if they were checked in the same period. -/
def certidaoValida (acto : Date) (c : Certidao) : Bool :=
  dentroDaAntecedencia c.data acto 3 && (!c.porTituloECaderneta || c.deTeor)

/-- Act on 31 May: the certidão may be of 28 February, not of the 27th. -/
example :
    certidaoValida ⟨2026, 5, 31⟩ ⟨⟨2026, 2, 28⟩, false, true⟩ = true ∧
    certidaoValida ⟨2026, 5, 31⟩ ⟨⟨2026, 2, 27⟩, false, true⟩ = false := by decide

/-- Documents shown for the justification. -/
structure DocumentosJustificacao where
  fim : FimJustificacao
  /-- Predial: certidão of omission of the properties or, if described, certidão de teor of the description and all
  inscriptions in force. -/
  certidaoPredial : Option Certidao
  prediosDescritos : Bool
  /-- Predial: certidão de teor of the matrix inscription. -/
  certidaoMatricial : Option Certidao
  /-- Commercial: date of the certidão de teor of the matrícula and the inscriptions in force. -/
  certidaoMatricula : Option Date
  reatamentoOuNovoTratoSucessivo : Bool
  documentosDasTransmissoes : Bool
  impossibilidadeAfirmada : Bool

/-- Source: DL 207/1995 [anexo] art. 98 n.ºs 1 to 4 (vigor 1900-01-01). The escritura de justificação is instructed with the
documents: for land registry, the certidões of omission or teor and of the matrix, valid three months; for commercial
registry, the certidão de teor da matrícula; and for reatamento or new trato (n.º 3), and in the commercial case (n.º 4),
the documents proving the transmissions before and after the justified fact, unless impossibility is affirmed. -/
def justificacaoInstruida (acto : Date) (d : DocumentosJustificacao) : Bool :=
  (match d.fim with
   | .registoPredial =>
     (match d.certidaoPredial with
      | none => false
      | some c => certidaoValida acto c && (c.deTeor == d.prediosDescritos)) &&
     (match d.certidaoMatricial with
      | none => false
      | some c => certidaoValida acto c && c.deTeor)
   | .registoComercial => d.certidaoMatricula.isSome) &&
  (match d.fim with
   | .registoPredial => !d.reatamentoOuNovoTratoSucessivo || d.documentosDasTransmissoes || d.impossibilidadeAfirmada
   | .registoComercial => d.documentosDasTransmissoes || d.impossibilidadeAfirmada)

/-- Source: DL 207/1995 [anexo] art. 99 n.º 1 (vigor 2002-01-01). In reatamento or new trato, when there is no title in which
the registered holder took part, the deed cannot be drawn without prior notification of the holder by the notary. -/
def podeLavrarJustificacaoComTrato (reatamentoOuNovoTrato faltaTituloComOTitularInscrito notificacaoPreviaEfectuada : Bool) : Bool :=
  !(reatamentoOuNovoTrato && faltaTituloComOTitularInscrito) || notificacaoPreviaEfectuada

/-- Source: DL 207/1995 [anexo] art. 99 n.º 3 (vigor 2002-01-01). Number of duplicates of the request and documents: one,
or, if more than one person must be notified, as many as there are persons living in separate households. -/
def duplicadosNecessarios (pessoasANotificar domiciliosSeparados : Nat) : Nat :=
  if pessoasANotificar ≤ 1 then 1 else domiciliosSeparados

/-- Source: DL 207/1995 [anexo] art. 99 n.º 2 (vigor 2002-01-01). A verbal request is put in writing in an "auto". -/
def pedidoRegularmenteFormulado (escrito verbal reduzidoAAuto : Bool) : Bool := escrito || (verbal && reduzidoAAuto)

/-- Source: DL 207/1995 [anexo] art. 99 n.º 4 (vigor 2002-01-01). After checking the request, the notary orders the
notification of the registered holder and at once also the edital notification of him or his heirs, regardless of
habilitação, for absence in an unknown place or death. -/
def ordemDeNotificacaoCompleta (ordenaNotificacaoDoTitular ordenaDeImediatoNotificacaoEditalDoTitularOuHerdeiros : Bool) : Bool :=
  ordenaNotificacaoDoTitular && ordenaDeImediatoNotificacaoEditalDoTitularOuHerdeiros

/-- Source: DL 207/1995 [anexo] art. 99 n.º 6 (vigor 2002-01-01). A personal notification of someone living outside the area
of the cartório may be requested by ofício precatório to the competent notary. -/
def podeRequisitarPorOficioPrecatorio (notificacaoPessoal residenteForaDaAreaDoCartorio : Bool) : Bool :=
  notificacaoPessoal && residenteForaDaAreaDoCartorio

/-- Source: DL 207/1995 [anexo] art. 99 n.º 7 (vigor 2002-01-01). The edital notification is made by posting notices for 30
days at the conservatória, at the seat of the junta de freguesia of the property (or of the company seat) and, when
justified, at that of the last known residence of the absent or dead person. -/
def editalConforme (diasAfixado : Nat) (conservatoria juntaDaSituacaoOuSede ultimaResidenciaJustifica juntaDaUltimaResidencia : Bool) :
    Bool :=
  30 ≤ diasAfixado && conservatoria && juntaDaSituacaoOuSede && (!ultimaResidenciaJustifica || juntaDaUltimaResidencia)

/-- Source: DL 207/1995 [anexo] art. 99 n.º 8 (vigor 2002-01-01). The prior notification does not admit opposition. -/
def admiteOposicaoNaNotificacaoPrevia : Bool := false

/-- Source: DL 207/1995 [anexo] art. 99 n.º 10 (vigor 2002-01-01). The deed states that the notification was made. -/
def escrituraMencionaNotificacao (notificacaoExigida mencionada : Bool) : Bool := !notificacaoExigida || mencionada

/-- Source: DL 207/1995 [anexo] art. 100 n.º 1 (vigor 1900-01-01). Last day to issue the extract of the deed for publication:
five days after its celebration. -/
def fimPrazoExtracto (celebracao : Dia) : Dia := celebracao + 5

/-- Where the extract must be published. -/
inductive LocalPublicacao
  | concelhoDoPredioOuSedeDaSociedade
  | regiao
  deriving DecidableEq, Repr

/-- Source: DL 207/1995 [anexo] art. 100 n.º 2 (vigor 1900-01-01). The publication is in one of the most read newspapers of
the concelho of the property or the seat of the company or, if there is none there, of the region. -/
def localDePublicacao (haJornalNoConcelho : Bool) : LocalPublicacao :=
  if haJornalNoConcelho then .concelhoDoPredioOuSedeDaSociedade else .regiao

/-- Source: DL 207/1995 [anexo] art. 101 n.ºs 1 to 5 (vigor 1900-01-01). A certidão of the deed (also in simultaneous
justification, n.º 5) may be issued: if no communication of a pending challenge was received, after 30 days from publication;
if one was received, only after the final decision is recorded (n.º 4); and a certidão for the purpose of challenge may be
issued at any time, saying so expressly (n.º 3). `impugnada` is the receipt of the communication that the challenger must
request of the court (n.º 1). -/
def certidaoPodeSerPassada (publicacao hoje : Dia) (impugnada decisaoDefinitivaAverbada paraImpugnacao mencionaOFim : Bool) : Bool :=
  (paraImpugnacao && mencionaOFim) ||
  (if impugnada then decisaoDefinitivaAverbada else publicacao + 30 < hoje)

/-! ## Artigos 121.º, 126.º and 129.º-B: protests -/

/-- Cases of artigo 121.º n.º 1. -/
inductive Causa121
  | faltaDeAceiteLetraADiaFixoOuATermoDaData
  | faltaDeAceiteLetraATermoDeVista
  | faltaDeDataNoAceiteDeLetraATermoDeVista
  | faltaDePagamentoLetraADiaFixoOuATermo
  | faltaDePagamentoLetraAVista
  /-- Artigos 66.º and 68.º of the Lei Uniforme Relativa às Letras e Livranças. -/
  | casosDosArtigos66e68DaLU
  deriving DecidableEq, Repr

/-- Dates of the bill, from the Lei Uniforme, as inputs. -/
structure Letra121 where
  /-- Last day on which the bill can be presented for acceptance. -/
  ultimoDiaDeApresentacaoAoAceite : Dia
  /-- The day, or the last of the days, on which the bill is payable. -/
  ultimoDiaPagavel : Dia
  /-- Last day of the period in which a bill payable at sight can be presented for payment. -/
  fimDoPrazoDePagamentoAVista : Dia

/-- Source: DL 207/1995 [anexo] art. 121 n.º 1 (vigor 1900-01-01). First and last day of presentation for protest, by case
(`uteis` is the business-day calendar): a) until the last day for acceptance; b) until the end of the period of a);
c) one of the two business days after the payable day; d) within the period for payment at sight; e) no limit stated. -/
def intervalo121 (uteis : Nat → Bool) (l : Letra121) : Causa121 → Dia × Option Dia
  | .faltaDeAceiteLetraADiaFixoOuATermoDaData => (0, some l.ultimoDiaDeApresentacaoAoAceite)
  | .faltaDeAceiteLetraATermoDeVista => (0, some l.ultimoDiaDeApresentacaoAoAceite)
  | .faltaDeDataNoAceiteDeLetraATermoDeVista => (0, some l.ultimoDiaDeApresentacaoAoAceite)
  | .faltaDePagamentoLetraADiaFixoOuATermo => (addC uteis l.ultimoDiaPagavel 1, some (addC uteis l.ultimoDiaPagavel 2))
  | .faltaDePagamentoLetraAVista => (0, some l.fimDoPrazoDePagamentoAVista)
  | .casosDosArtigos66e68DaLU => (0, none)

/-- Source: DL 207/1995 [anexo] art. 121 n.º 1 (vigor 1900-01-01). The presentation for protest is in time: within the
interval of the case and, on its last day, at least one hour before the end of the last regulatory period of service
(`minuto` and `fimDoServico` are minutes of the day). -/
def apresentacaoEmTempo (uteis : Nat → Bool) (l : Letra121) (c : Causa121) (dia minuto fimDoServico : Nat) : Bool :=
  (intervalo121 uteis l c).1 ≤ dia &&
    match (intervalo121 uteis l c).2 with
    | none => true
    | some h => dia < h || (dia == h && minuto + 60 ≤ fimDoServico)

/-- Source: DL 207/1995 [anexo] art. 121 n.º 2 (vigor 1900-01-01). Protests have effect from the date of presentation. -/
def efeitosDoProtestoDesde (apresentacao : Dia) : Dia := apresentacao

/-- Source: DL 207/1995 [anexo] art. 126 n.º 1 (vigor 1900-01-01). Window for drawing the protest of a bill not withdrawn by
the presenter: after five days from the dispatch of the notification letter (from the sixth day) and up to ten days from
presentation. -/
def protestoEmTempo (expedicaoDaCarta apresentacao dia : Dia) : Bool :=
  expedicaoDaCarta + 6 ≤ dia && dia ≤ apresentacao + 10

/-- Source: DL 207/1995 [anexo] art. 126 n.º 1 (vigor 1900-01-01). Protests are drawn in the order of presentation: the
presentation days of the protests, in the order in which they are drawn, never decrease. -/
def emOrdemDeApresentacao : List Dia → Bool
  | a :: b :: r => a ≤ b && emOrdemDeApresentacao (b :: r)
  | _ => true

/-- Source: DL 207/1995 [anexo] art. 126 n.º 2 (vigor 1900-01-01). The notary protests against all the obligated parties. -/
def protestoContraTodos (obrigados protestados : List Nat) : Bool := obrigados.all protestados.contains

/-- The window of artigo 126.º n.º 1 is empty exactly when the letter was dispatched more than four days after presentation. -/
theorem janela126_vazia (exp apr : Nat) :
    (∀ d : Nat, protestoEmTempo exp apr d = false) ↔ apr + 4 < exp := by
  constructor
  · intro h
    have := h (exp + 6)
    simp [protestoEmTempo] at this
    omega
  · intro h d
    simp only [protestoEmTempo, Bool.and_eq_false_iff, decide_eq_false_iff_not]
    by_cases h1 : exp + 6 ≤ d
    · right; exact Nat.not_le.mpr (by omega)
    · left; exact h1

/-- Source: DL 207/1995 [anexo] art. 129-B n.º 1 (vigor 1998-12-02). The bank notifies whoever must accept or pay, and all those
liable to the holder, on the day of presentation or on the first business day after it: last day of the notification. -/
def fimPrazoNotificacaoBancaria (uteis : Nat → Bool) (apresentacao : Dia) : Dia := addC uteis apresentacao 1

/-- Source: DL 207/1995 [anexo] art. 129-B n.ºs 1 and 2 (vigor 1998-12-02). The notification is in time: made by registered
post, not before the presentation and no later than the first business day after it. -/
def notificacaoBancariaEmTempo (uteis : Nat → Bool) (apresentacao dia : Dia) (cartaRegistada : Bool) : Bool :=
  cartaRegistada && apresentacao ≤ dia && dia ≤ fimPrazoNotificacaoBancaria uteis apresentacao

/-- Source: DL 207/1995 [anexo] art. 129-B n.º 3 (vigor 1998-12-02). Last day to present at the private cartório the copies of
the letters with the registration slips: three days from their dispatch. -/
def fimPrazoCopiasNoCartorio (expedicao : Dia) : Dia := expedicao + 3

/-- Source: DL 207/1995 [anexo] art. 129-B n.º 4 (vigor 1998-12-02). A collective registration of the letters is allowed
whenever it is justified. -/
def registoColectivoPermitido (justifica : Bool) : Bool := justifica

/-- With dispatch on the first business day after a Friday presentation, in a calendar of Monday to Friday, the window of
artigo 126.º n.º 1 has two days: presentation plus 9 and plus 10. Example for 1 January 2027, a Friday. -/
theorem janela126_apos_sexta :
    let apr := Date.toDays ⟨2027, 1, 1⟩
    fimPrazoNotificacaoBancaria Law.Prazos.bizW apr = apr + 3 ∧
    (List.range 12).filter (fun k => protestoEmTempo (apr + 3) apr (apr + k)) = [9, 10] := by
  decide +kernel

/-! ## Artigo 137.º, 159.º: deadlines of the cartório -/

/-- Source: DL 207/1995 [anexo] art. 137 (vigor 1900-01-01). Last day for the cartório to fulfil the duties of the previous
articles: three days (the text does not say from when; `inicio` is the start). -/
def fimPrazoDeveresDoCartorio (inicio : Dia) : Dia := inicio + 3

/-- Source: DL 207/1995 [anexo] art. 159 n.º 1 (vigor 1900-01-01). Last day to issue certificates, certidões and similar
documents: three business days from the request (`uteis` is the business-day calendar). -/
def fimPrazoCertidao (uteis : Nat → Bool) (pedido : Dia) : Dia := addC uteis pedido 3

/-- Source: DL 207/1995 [anexo] art. 159 n.º 2 (vigor 1900-01-01). Documents requested urgently are issued with preference over
other service, within at most twenty-four hours: last hour, counted from hour 0 of day 0. -/
def fimPrazoUrgenteHoras (pedidoEmHoras : Nat) : Nat := pedidoEmHoras + 24

/-- Source: DL 207/1995 [anexo] art. 159 n.º 3 (vigor 1900-01-01). When issue is requested urgently the emolument is doubled,
and the interested party must be warned of it. -/
def emolumentoUrgente (emolumentoNormal : Law.Cents) : Law.Cents := 2 * emolumentoNormal

/-- Source: DL 207/1995 [anexo] art. 159 n.º 3 (vigor 1900-01-01). The urgent request is handled correctly only if the
interested party was warned that the emolument is doubled. -/
def urgenciaCorrectamenteTratada (urgente advertidoDoDobro : Bool) : Bool := !urgente || advertidoDoDobro

/-- The urgent deadline never falls after the end of the day of the ordinary deadline of three business days. -/
theorem urgente_nao_excede_ordinario (uteis : Nat → Bool) (pedidoEmHoras : Nat) :
    fimPrazoUrgenteHoras pedidoEmHoras ≤ (fimPrazoCertidao uteis (pedidoEmHoras / 24) + 1) * 24 := by
  have := Law.Prazos.addC_ge uteis (pedidoEmHoras / 24) 3
  unfold fimPrazoUrgenteHoras fimPrazoCertidao
  omega

/-! ## Artigo 162.º-B: certificate for transfer of the seat of an SE -/

/-- Source: DL 207/1995 [anexo] art. 162-B n.º 2 (vigor 2005-01-05). The company's request, written or verbal (then put in an
"auto"), states the identity of the partner, the intention to acquire (or have a third party acquire) the holding because
of the withdrawal right, and asks for a date for the deed and notification of the partner. -/
def solicitacaoConforme (escrita verbalReduzidaAAuto identificaOSocio indicaIntencaoDeAquisicao pedeDataENotificacao : Bool) : Bool :=
  (escrita || verbalReduzidaAAuto) && identificaOSocio && indicaIntencaoDeAquisicao && pedeDataENotificacao

/-- Source: DL 207/1995 [anexo] art. 162-B n.º 3 (vigor 2005-01-05). Last day for the notary to notify the partner: three days
from the request. -/
def fimPrazoNotificacaoDoSocio (solicitacao : Dia) : Dia := solicitacao + 3

/-- Source: DL 207/1995 [anexo] art. 162-B n.º 3 (vigor 2005-01-05). The notification is by registered letter, with the
mentions of n.º 2 and the warning that unjustified absence on the date loses the right of withdrawal. -/
def cartaDeNotificacaoConforme (registada contemMencoesDoN2 contemCominacao : Bool) : Bool :=
  registada && contemMencoesDoN2 && contemCominacao

/-- Source: DL 207/1995 [anexo] art. 162-B n.º 4 (vigor 2005-01-05). The justification, with duly proved reason, is presented at
most five days from the fixed date. -/
def justificacaoValida (dataFixada : Dia) (apresentadaEm : Option Dia) (motivoComprovado : Bool) : Bool :=
  motivoComprovado &&
    match apresentadaEm with
    | none => false
    | some j => j ≤ dataFixada + 5

/-- What the notary does. -/
inductive Decisao162B
  | socioCompareceu
  /-- Justification still possible: the notary cannot yet certify the loss. -/
  | aguardaFimDoPrazoDeJustificacao
  /-- New date to fix and notify, by this day. -/
  | fixaNovaData (ate : Dia)
  | certificaPerdaDoDireito
  deriving DecidableEq, Repr

/-- Source: DL 207/1995 [anexo] art. 162-B n.ºs 4 to 6 (vigor 2005-01-05). If the partner attends, nothing follows. If absent
with valid justification, the notary fixes a new date within three days (read: from the justification) and notifies the
partner and the company. If absent without valid justification, and the five days are over, the notary records in the
certificate the loss of the right for a reason attributable to the partner. -/
def decisao162B (compareceu : Bool) (dataFixada hoje : Dia) (justificacao : Option Dia) (motivoComprovado : Bool) : Decisao162B :=
  if compareceu then .socioCompareceu
  else if justificacaoValida dataFixada justificacao motivoComprovado then
    .fixaNovaData ((justificacao.getD 0) + 3)
  else if dataFixada + 5 < hoje then .certificaPerdaDoDireito
  else .aguardaFimDoPrazoDeJustificacao

/-- The loss of the right is never certified while the justification can still be presented in time. -/
theorem sem_perda_antes_do_fim_do_prazo (c : Bool) (fixada hoje : Nat) (j : Option Nat) (m : Bool) (h : hoje ≤ fixada + 5) :
    decisao162B c fixada hoje j m ≠ .certificaPerdaDoDireito := by
  unfold decisao162B
  split
  · simp
  · split
    · simp
    · split
      · rename_i h3
        exact absurd h (Nat.not_le.mpr (by omega))
      · simp

/-! ## Artigos 176.º and 177.º: appeal against a refusal -/

/-- Source: DL 207/1995 [anexo] art. 176 (vigor 1900-01-01). Last hour (counted from hour 0 of day 0) for the notary to
deliver the dated exposition of the reasons for the refusal: forty-eight hours from the declaration of intent to appeal. -/
def fimPrazoExposicaoHoras (declaracaoEmHoras : Nat) : Nat := declaracaoEmHoras + 48

/-- Alternative reading of artigo 176.º: two days, ending with the second day after that of the declaration. -/
def fimPrazoExposicaoHorasEmDias (declaracaoEmHoras : Nat) : Nat := (declaracaoEmHoras / 24 + 2) * 24 + 23

/-- The day reading is never shorter than the hour reading, and equal only if the declaration is in the last hour of a day. -/
theorem leituras176 (h : Nat) :
    fimPrazoExposicaoHoras h ≤ fimPrazoExposicaoHorasEmDias h ∧
      (fimPrazoExposicaoHoras h = fimPrazoExposicaoHorasEmDias h ↔ h % 24 = 23) := by
  unfold fimPrazoExposicaoHoras fimPrazoExposicaoHorasEmDias
  omega

/-- Source: DL 207/1995 [anexo] art. 177 n.º 1 (vigor 1900-01-01). Last day to file the petition of appeal at the notarial
office: fifteen days (two weeks by the Código Civil, `ccEff`) after delivery of the exposition. -/
def fimPrazoPeticaoDeRecurso (entregaDaExposicao : Dia) : Dia := entregaDaExposicao + ccEff 15

/-- Source: DL 207/1995 [anexo] art. 177 n.ºs 1 and 2 (vigor 1900-01-01). The petition is addressed to the juiz de direito,
filed at the notarial office with the notary's exposition, and concludes by asking that the act be performed. -/
def peticaoConforme (dirigidaAoJuiz apresentadaNaRepartiçãoNotarial acompanhadaDaExposicao pedeARealizacaoDoActo : Bool) : Bool :=
  dirigidaAoJuiz && apresentadaNaRepartiçãoNotarial && acompanhadaDaExposicao && pedeARealizacaoDoActo

end Law.Acts.DL_207_1995.P001
