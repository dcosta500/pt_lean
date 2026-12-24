import Law.Prazos.Counting
import Law.Prazos.Auxiliares

/-!
# DL 224/1984 (Código do Registo Predial): batch 001

## Formalized
Decreto art. 6 (transitional); Código arts. 2, 5, 8-C, 11, 12, 16-B, 28-A, 28-C, 31, 38, 44, 57, 71, 73, 75, 78, 92, 97,
110, 113, 117-F, 117-G, 117-H.

## Modelling choices
* Money is `Cents`: 5 000 € is `500000`. Percentages are exact integer comparisons (`100 * diferença ≤ pct * maior`).
* Dates are `Law.Date`. A period "de N dias" is `Date.addDays`; "de N meses/anos" is `Law.Prazos.addMonths` (Código Civil
  art. 279 c): same day, or the last day of a shorter month). The statute does not say whether the days of these
  registry periods are continuous or úteis, so they are continuous (the general rule) except where "dia útil" is written
  (arts. 75 n.º 3 and 113 n.º 2), which uses a calendar `Law.Prazos.Cal`. Weekend/holiday rollover
  of the last day is encoded only in arts. 16-B n.º 5 and 92 n.º 5. A period "decorrido" (arts. 12,
  97) has run out only
  on the day after its last day, so "caducado" means `fim < hoje`; a period "dentro de" is met by acts on or before the
  last day.
* Facts of judgment or of the case (a request is "manifestamente improcedente", a document is "emitido", whether the
  owner is incapaz) are `Bool` or `Option Date` inputs. The value limit of art. 12 n.º 1, updatable by portaria
  (n.º 2), is a parameter whose default is 5 000 €. The entry-into-force date of art. 6 is a parameter.
* Lists of alíneas are enumerated with the statute's letters (there is no `k`; `j)` is followed by `l)`; art. 92 n.º 1
  has no `o)`, it is revoked).

## Readings
* Art. 5 n.º 1 "depois da data do respectivo registo": effects against third parties exist at moments strictly after
  the registration date.
* Art. 5 n.º 4 and art. 2 n.º 1 m): "por mais de 6 anos" is more than 6 years (6 years exactly is not registable and
  is fully opposable, see `arrendamento_oponivel_sse_nao_registavel`).
* Art. 6 n.º 2 "nos 6 meses posteriores àquela data": after the entry date and up to six months from it.
* Art. 28-A "não exceder": equality is within the limit. Art. 28-C n.º 1 "no limite das percentagens" is the same
  test, so n.º 1 applies to a divergence within the art. 28-A limits (inclusive) and n.º 2 to a larger one.
* Art. 38 n.º 1 c): requires a registered owner/possessor who was notified and did not oppose within 15 days.
* Art. 44 n.º 5 c): for a transfer, i) (accounts) applies when both parties use payment accounts, ii) (unique
  transaction identifier or instrument) when either does not; the text "quando ... não realize" is read as replacing
  i) for that case.
* Art. 57 c): the court certificate is accepted only if the pensionist died more than five years ago.
* Art. 73 n.º 3 and 6: a request to obtain documents made in time suspends the refusal/provisoriedade until the n.º 6
  limit; if the documents arrive the registo is made normally (the text says only what happens if they do not).
* Art. 92 n.º 3: "se não forem também provisórias com outro fundamento" is modelled by an input giving the
  vigência of the other ground, which then prevails.
* Art. 97 n.º 2: "inferior a 5000 euros" dispenses regardless of capacity; the 10-year route needs capaz creditors.
* Art. 117-G n.º 2: "à sua notificação edital ou à dos seus herdeiros ... respectivamente": the absent holder is
  notified by edital, the heirs of a dead holder (without habilitação) also by edital.
* Arts. 16-B n.º 5 and 92 n.º 5: to propose the action and to register it are two acts, each with
  its own end. The action is proposed in court, so the end passes from a Sunday, a holiday or the
  judicial holidays (Código Civil, arts. 279 e) and 296). The registo passes from a Saturday, a
  Sunday or a holiday (art. 155 n.º 3), so in the judicial holidays its last day comes first. The
  other reading: the application may be filed during the judicial holidays, so they are not equated
  to Sundays.
* A window of some months before a date is counted back from that date (`Law.Prazos.mesesAntes`): it
  starts on the corresponding day, or at the end of a shorter month. So is the year of
  art. 44 n.º 2. In art. 31 n.º 5 («há menos de um ano») the corresponding day is already out.

## Findings
None. Checked: art. 12 lets voluntary mortgages above the value limit never lapse (a deliberate cliff, see
`hipoteca_voluntaria_acima_do_limite_nao_caduca`); arts. 2 and 5 n.º 5 agree on the 6-year line.

## Left out
Art. 2 n.º 1 alíneas whose condition is only the type of fact are not detailed beyond the letter; art. 8-C n.os 5 and 6
(revoked); art. 11 n.º 4 and art. 71 n.º 3 (annotation duties with no condition); art. 16-B n.º 3 (communication to the
Ministério Público); art. 28-C n.º 4; art. 73 n.os 8 and 10, art. 75 n.º 4 detail beyond `podeFazerAntes`; art. 78 n.º 1;
art. 92 n.º 10 and the reference to art. 119 n.º 5 in n.º 5; art. 110 n.os 3 to 5 (electronic form and probative value);
art. 117-F n.os 4 and 5 (impugnação procedure: only the outcome of n.os 7 and 8 is encoded); art. 117-G n.os 1, 3, 4, 5
(revoked or reference to the CPC); art. 117-H n.os 3, 6 and 7 (procedure and publication).
-/

namespace Law.Acts.DL_224_1984.P001

open Law
open Law.Prazos (addMonths mesesAntes emFalta passaFimEmJuizo passaFimNoRegisto)

/-- `hoje` is after the last day of a period of `meses` months starting on `inicio`. -/
def decorrido (inicio : Date) (meses : Nat) (hoje : Date) : Bool := decide (addMonths inicio meses < hoje)

/-- `ato` is within `meses` months after `inicio` (on or before the last day). -/
def dentroDeMeses (inicio : Date) (meses : Nat) (ato : Date) : Bool := decide (ato ≤ addMonths inicio meses)

/-- `ato` is within `dias` days after `inicio` (on or before the last day). -/
def dentroDeDias (inicio : Date) (dias : Nat) (ato : Date) : Bool := decide (ato ≤ inicio.addDays dias)

/-- On the day `hoje`, one of the two acts is missing after the end of its own period: the action
proposed in court, or registered.
Source: DL 47344/1966 [anexo] art. 279 e) (vigor 1900-01-01), for the action.
Source: DL 224/1984 [decreto] art. 155 n.º 3 (vigor 2013-09-01), for the registo. -/
def acaoOuRegistoEmFalta (fim hoje : Date) (acaoProposta acaoRegistada : Option Date) : Bool :=
  emFalta (passaFimEmJuizo fim) hoje acaoProposta ||
    emFalta (passaFimNoRegisto fim) hoje acaoRegistada

/-! ## Decreto art. 6: transitional rules -/

/-- Source: DL 224/1984 [decreto] art. 6 n.º 1 (vigor 1900-01-01). The time elapsed before the entry into force counts:
the period of artigos 12 n.os 1 e 3 and 92 n.º 3 of the Código starts on the date of the fact, not on the entry date. -/
def inicioDaContagem (inicioDoFacto _entradaEmVigor : Date) : Date := inicioDoFacto

/-- Source: DL 224/1984 [decreto] art. 6 n.º 2 (vigor 1900-01-01). A registo not subject to caducidade under the former
law may be renewed in the 6 months after the entry-into-force date. -/
def renovacaoTransitoriaPermitida (entradaEmVigor dataRenovacao : Date) (semCaducidadeLeiAnterior : Bool) : Bool :=
  semCaducidadeLeiAnterior && decide (entradaEmVigor < dataRenovacao) && dentroDeMeses entradaEmVigor 6 dataRenovacao

/-! ## Art. 2: factos sujeitos a registo -/

/-- The alíneas of art. 2 n.º 1 (no `k`). -/
inductive Alinea2
  | a | b | c | d | e | f | g | h | i | j | l | m | n | o | p | q | r | s | t | u | v | x | z | aa
  deriving DecidableEq, Repr

/-- A fact seen under art. 2: the alínea it falls under and the circumstances the text conditions it on. -/
structure Facto2 where
  alinea : Alinea2
  /-- alínea a) with n.º 2: the effect is only the communicability of goods from the matrimonial regime. -/
  soComunicabilidadeMatrimonial : Bool := false
  /-- alínea f): real effect was attributed to the promise / preference pact. -/
  eficaciaReal : Bool := false
  /-- alínea m): duration of the lease in years, and whether it is a rural lease. -/
  duracaoArrendamentoAnos : Nat := 0
  arrendamentoRural : Bool := false
  /-- alínea x): a mortgage is to be registered on the right granted. -/
  seQuerHipotecar : Bool := false

/-- Source: DL 224/1984 [decreto] art. 2 n.os 1 e 2 (vigor 2017-05-31). Whether a fact is subject to registo: every
listed alínea, with the conditions of a) (n.º 2), f) (real effect), m) (lease over 6 years, not rural) and x) (mortgage
intended). -/
def sujeitoARegisto (f : Facto2) : Bool :=
  match f.alinea with
  | .a => !f.soComunicabilidadeMatrimonial
  | .f => f.eficaciaReal
  | .m => decide (6 < f.duracaoArrendamentoAnos) && !f.arrendamentoRural
  | .x => f.seQuerHipotecar
  | _ => true

/-! ## Art. 5: oponibilidade a terceiros -/

/-- A fact subject to registo, for art. 5. -/
structure Facto5 where
  /-- Date of the registo, if registered. -/
  dataRegisto : Option Date
  /-- n.º 2 a): acquisition founded on usucapião of the rights of art. 2 n.º 1 a). -/
  usucapiao : Bool := false
  /-- n.º 2 b): apparent easement. -/
  servidaoAparente : Bool := false
  /-- n.º 2 c): goods still undetermined (not yet specified). -/
  bensIndeterminados : Bool := false

/-- Source: DL 224/1984 [decreto] art. 5 n.os 1 e 2 (vigor 1900-01-01). A fact produces effects against third parties at
`momento` if it is within an exception of n.º 2, or if it was registered and `momento` is after the registration date. -/
def produzEfeitosContraTerceiros (f : Facto5) (momento : Date) : Bool :=
  f.usucapiao || f.servidaoAparente || f.bensIndeterminados ||
    (match f.dataRegisto with
     | some r => decide (r < momento)
     | none => false)

/-- Source: DL 224/1984 [decreto] art. 5 n.º 3 (vigor 1900-01-01). The lack of registo may be invoked unless against
whoever was obliged to promote it, or that person's heirs. -/
def faltaDeRegistoOponivel (obrigadoAPromover herdeiroDoObrigado : Bool) : Bool :=
  !(obrigadoAPromover || herdeiroDoObrigado)

/-- Source: DL 224/1984 [decreto] art. 5 n.º 4 (vigor 1900-01-01). Third party for registo purposes: acquired from a
common author rights incompatible with each other. -/
def eTerceiro (adquiriuDeAutorComum direitosIncompativeis : Bool) : Bool :=
  adquiriuDeAutorComum && direitosIncompativeis

/-- Source: DL 224/1984 [decreto] art. 5 n.º 5 (vigor 1900-01-01). Duration (in years) of an unregistered lease that can
be opposed to third parties: at most 6 years. -/
def duracaoOponivelArrendamentoNaoRegistado (duracaoAnos : Nat) : Nat := min duracaoAnos 6

/-- Cross-article: a lease is fully opposable without registo exactly when it is not registable under art. 2 n.º 1 m)
(non-rural lease). -/
theorem arrendamento_oponivel_sse_nao_registavel (anos : Nat) :
    (duracaoOponivelArrendamentoNaoRegistado anos = anos) ↔
      (sujeitoARegisto { alinea := .m, duracaoArrendamentoAnos := anos } = false) := by
  unfold duracaoOponivelArrendamentoNaoRegistado sujeitoARegisto
  simp only [Bool.and_eq_false_iff, Bool.not_false, Bool.and_true, decide_eq_false_iff_not]
  constructor <;> intro h <;> omega

/-- A lease over six years is registable and an unregistered one loses what exceeds 6 years. -/
theorem arrendamento_longo_perde_excesso (anos : Nat) (h : 6 < anos) :
    sujeitoARegisto { alinea := .m, duracaoArrendamentoAnos := anos } = true ∧
      duracaoOponivelArrendamentoNaoRegistado anos = 6 := by
  unfold duracaoOponivelArrendamentoNaoRegistado sujeitoARegisto
  simp [h]
  omega

/-! ## Art. 8-C: prazos para promover o registo -/

/-- The cases of art. 8-C with their starting date. -/
inductive Facto8C
  /-- n.º 1: facts titled on this date (residual rule). -/
  | geral (titulacao : Date)
  /-- n.º 2: acções of artigo 3 n.º 1 a) and b), obligatory registo: the date of the audiência de julgamento. -/
  | acaoObrigatoria (audienciaJulgamento : Date)
  /-- n.º 3: final decisions of those acções: date of the trânsito em julgado. -/
  | decisaoFinal (transito : Date)
  /-- n.º 4: providências cautelares of artigo 3 n.º 1 d) and the act of artigo 2 n.º 1 p): date titled. -/
  | providenciaOuApreensao (titulacao : Date)
  /-- n.º 7: facts titled in a competent registry service. -/
  | tituladoNoServico (titulacao : Date)
  /-- n.º 8: change of area, matriz article, freguesia or concelho: date of the georeferenced representation. -/
  | alteracaoArea (representacao : Date)

/-- Source: DL 224/1984 [decreto] art. 8-C n.os 1 a 4, 7 e 8 (vigor 2026-04-16). Last day to request the registo: 2 months
(n.º 1, n.º 8), 10 days after the hearing (n.º 2), 1 month (n.os 3 and 4), the same day (n.º 7, "imediatamente"). -/
def limitePedidoRegisto : Facto8C → Date
  | .geral d => addMonths d 2
  | .acaoObrigatoria d => d.addDays 10
  | .decisaoFinal d => addMonths d 1
  | .providenciaOuApreensao d => addMonths d 1
  | .tituladoNoServico d => d
  | .alteracaoArea d => addMonths d 2

/-- Source: DL 224/1984 [decreto] art. 8-C n.os 1 a 4, 7 e 8 (vigor 2026-04-16). The request was made in time. -/
def pedidoTempestivo (f : Facto8C) (dataPedido : Date) : Bool := decide (dataPedido ≤ limitePedidoRegisto f)

/-! ## Art. 11: caducidade -/

/-- Source: DL 224/1984 [decreto] art. 11 n.º 3 (vigor 1900-01-01). Months of vigência of a provisional registo: 6,
unless another provision says otherwise. -/
def vigenciaProvisorioMeses (outraDisposicao : Option Nat) : Nat := outraDisposicao.getD 6

/-- Source: DL 224/1984 [decreto] art. 11 n.os 2 e 3 (vigor 1900-01-01). A provisional registo made on `inicio` has lapsed
at `hoje` if its vigência has run out and it was neither converted into definitive nor renewed within it. -/
def provisorioCaducou (inicio : Date) (outraDisposicao : Option Nat) (convertidoEm renovadoEm : Option Date)
    (hoje : Date) : Bool :=
  let meses := vigenciaProvisorioMeses outraDisposicao
  let salvo (d : Option Date) : Bool := match d with
    | some x => dentroDeMeses inicio meses x
    | none => false
  decorrido inicio meses hoje && !(salvo convertidoEm) && !(salvo renovadoEm)

/-- Source: DL 224/1984 [decreto] art. 11 n.º 1 (vigor 1900-01-01). A registo lapses by the end of the duration of the
negócio (`none`: no fixed duration). -/
def caducouPorDuracaoDoNegocio (fimDoNegocio : Option Date) (hoje : Date) : Bool :=
  match fimDoNegocio with
  | some f => decide (f < hoje)
  | none => false

/-! ## Art. 12: prazos especiais de caducidade -/

/-- The registos of art. 12. -/
inductive Registo12
  | hipotecaJudicial | hipotecaVoluntaria | hipotecaLegal | penhor | consignacaoDeRendimentos
  | renunciaIndemnizacao | onusReducaoDoacoes | servidao | usufruto | usoHabitacao | hipotecaPensoes
  deriving DecidableEq, Repr

/-- Source: DL 224/1984 [decreto] art. 12 n.º 1 (vigor 2008-07-21). The value limit in force: 5 000 €. -/
def limiteValorPadrao : Cents := 500000

/-- Source: DL 224/1984 [decreto] art. 12 n.os 1, 3 e 4 (vigor 2008-07-21). Years after which a registo lapses (`none`:
never): 10 for judicial mortgages of any value and for voluntary or legal mortgages, penhor and consignação of value at
most `limite` (n.º 2: updatable); 20 for the waiver of indemnity and the onus of reduction; 50 for easements, usufruct,
use and habitation and mortgages securing periodic pensions. -/
def anosDeCaducidade (limite : Cents) : Registo12 → Cents → Option Nat
  | .hipotecaJudicial, _ => some 10
  | .hipotecaVoluntaria, v => if v ≤ limite then some 10 else none
  | .hipotecaLegal, v => if v ≤ limite then some 10 else none
  | .penhor, v => if v ≤ limite then some 10 else none
  | .consignacaoDeRendimentos, v => if v ≤ limite then some 10 else none
  | .renunciaIndemnizacao, _ => some 20
  | .onusReducaoDoacoes, _ => some 20
  | .servidao, _ => some 50
  | .usufruto, _ => some 50
  | .usoHabitacao, _ => some 50
  | .hipotecaPensoes, _ => some 50

/-- Source: DL 224/1984 [decreto] art. 12 n.os 1, 3 e 4 (vigor 2008-07-21). The day the period starts: the date of the
registo, except for the onus of reduction, counted from the death of the donor (`none` while alive). -/
def inicioDoPrazo12 (t : Registo12) (dataRegisto : Date) (mortePorDoador : Option Date) : Option Date :=
  match t with
  | .onusReducaoDoacoes => mortePorDoador
  | _ => some dataRegisto

/-- Source: DL 224/1984 [decreto] art. 12 n.os 1 a 5 (vigor 2008-07-21). Last day of the period after `renovacoes`
renewals, each for a period of equal duration (n.º 5). -/
def fimDoPrazo12 (limite : Cents) (t : Registo12) (valor : Cents) (dataRegisto : Date) (mortePorDoador : Option Date)
    (renovacoes : Nat) : Option Date :=
  match anosDeCaducidade limite t valor, inicioDoPrazo12 t dataRegisto mortePorDoador with
  | some a, some i => some (addMonths i (12 * a * (renovacoes + 1)))
  | _, _ => none

/-- Source: DL 224/1984 [decreto] art. 12 n.os 1 a 5 (vigor 2008-07-21). The registo has lapsed at `hoje`. -/
def caducou12 (limite : Cents) (t : Registo12) (valor : Cents) (dataRegisto : Date) (mortePorDoador : Option Date)
    (renovacoes : Nat) (hoje : Date) : Bool :=
  match fimDoPrazo12 limite t valor dataRegisto mortePorDoador renovacoes with
  | some f => decide (f < hoje)
  | none => false

/-- A voluntary mortgage above the limit never lapses, one at the limit lapses after 10 years: a cliff of one cent. -/
theorem hipoteca_voluntaria_acima_do_limite_nao_caduca (limite v : Cents) :
    (anosDeCaducidade limite .hipotecaVoluntaria v = if v ≤ limite then some 10 else none) ∧
    (limite < v → anosDeCaducidade limite .hipotecaVoluntaria v = none) := by
  refine ⟨rfl, fun h => ?_⟩
  have : ¬ v ≤ limite := Int.not_le.mpr h
  simp [anosDeCaducidade, this]

/-- A judicial mortgage lapses after 10 years whatever the value, so above the limit it is the only mortgage that lapses
at 10 years. -/
theorem so_hipoteca_judicial_caduca_acima_do_limite (limite v : Cents) (h : limite < v) (t : Registo12)
    (ht : anosDeCaducidade limite t v = some 10) : t = .hipotecaJudicial := by
  have hn : ¬ v ≤ limite := Int.not_le.mpr h
  cases t <;> simp [anosDeCaducidade, hn] at ht ⊢

/-! ## Art. 16-B: invocação da falsidade dos documentos -/

/-- Who asks for the annotation. -/
inductive Requerente
  | autoridadeJudiciaria | entidadeInvestigacaoCriminal | autorDoDocumento | sujeitoDoFacto | outro
  deriving DecidableEq, Repr

/-- Source: DL 224/1984 [decreto] art. 16-B n.º 2 (vigor 2013-09-01). Interested persons: judicial authorities, criminal
investigation entities, the author of the document and the subjects of the fact. -/
def eInteressado16B : Requerente → Bool
  | .outro => false
  | _ => true

/-- Source: DL 224/1984 [decreto] art. 16-B n.º 1 (vigor 2013-09-01). The annotation may be requested by an interested
person with a reasoned request. -/
def podePedirAnotacaoFalsidade (r : Requerente) (requerimentoFundamentado : Bool) : Bool :=
  eInteressado16B r && requerimentoFundamentado

/-- Source: DL 224/1984 [decreto] art. 16-B n.º 4 (vigor 2013-09-01). A registo made while the annotation or the action is
pending and that depends directly or indirectly on the registo concerned is provisional by natureza (artigo 92 n.º 2 b)). -/
def provisorioPorFalsidadePendente (dependeDoRegistoVisado pendenteAnotacaoOuAcao : Bool) : Bool :=
  dependeDoRegistoVisado && pendenteAnotacaoOuAcao

/-- Source: DL 224/1984 [decreto] art. 16-B n.º 5 (vigor 2013-09-01). The annotation is made void if the action was not
both proposed and registered within 60 days of the communication. -/
def anotacaoFalsidadeInutilizada (comunicacao : Date) (acaoProposta acaoRegistada : Option Date)
    (hoje : Date) : Bool :=
  acaoOuRegistoEmFalta (comunicacao.addDays 60) hoje acaoProposta acaoRegistada

/-- The 60 days end on a holiday, Friday, 25 April 2025: the action may be proposed until Saturday
the 26th, and registered until Monday the 28th. -/
example : [(26, 28), (27, 28), (26, 29)].map (fun (p, r) =>
    anotacaoFalsidadeInutilizada ⟨2025, 2, 24⟩ (some ⟨2025, 4, p⟩) (some ⟨2025, 4, r⟩)
      ⟨2025, 5, 2⟩) = [false, true, true] := by
  decide +kernel

/-! ## Art. 28-A: dispensa de harmonização -/

/-- The kinds of prédio of art. 28-A. -/
inductive TipoPredio
  | rusticoSemCadastroGeometrico | rusticoComCadastroGeometrico | urbanoOuTerrenoParaConstrucao
  deriving DecidableEq, Repr

/-- Source: DL 224/1984 [decreto] art. 28-A (vigor 2008-07-21). The limit in percent: 20, 5 or 10. -/
def percentagemLimite : TipoPredio → Nat
  | .rusticoSemCadastroGeometrico => 20
  | .rusticoComCadastroGeometrico => 5
  | .urbanoOuTerrenoParaConstrucao => 10

/-- Source: DL 224/1984 [decreto] art. 28-A (vigor 2008-07-21). Harmonisation is dispensed if the difference between the
two areas does not exceed the limit percentage of the larger area (areas in any common unit). -/
def dispensaHarmonizacao (t : TipoPredio) (area1 area2 : Nat) : Bool :=
  decide (100 * (max area1 area2 - min area1 area2) ≤ percentagemLimite t * max area1 area2)

theorem dispensa_simetrica (t : TipoPredio) (a b : Nat) : dispensaHarmonizacao t a b = dispensaHarmonizacao t b a := by
  unfold dispensaHarmonizacao
  rw [Nat.max_comm, Nat.min_comm]

/-- The 5 % limit (rústico with cadastro) is the strictest: what it dispenses is dispensed for every kind. -/
theorem dispensa_cadastro_implica (t : TipoPredio) (a b : Nat)
    (h : dispensaHarmonizacao .rusticoComCadastroGeometrico a b = true) : dispensaHarmonizacao t a b = true := by
  unfold dispensaHarmonizacao at *
  cases t <;> simp [percentagemLimite] at * <;> omega

/-- Urban prédios (10 %) are dispensed whenever a rústico without cadastro (20 %) is not, only below that limit. -/
theorem dispensa_urbano_implica_rustico (a b : Nat)
    (h : dispensaHarmonizacao .urbanoOuTerrenoParaConstrucao a b = true) :
    dispensaHarmonizacao .rusticoSemCadastroGeometrico a b = true := by
  unfold dispensaHarmonizacao at *
  simp [percentagemLimite] at *
  omega

/-! ## Art. 28-C: erro de medição -/

/-- Kind of matriz. -/
inductive Matriz | cadastral | naoCadastral
  deriving DecidableEq, Repr

/-- Documents presented for n.º 2. -/
structure Prova28C where
  /-- a): matriz inscription showing the rectification of the area. -/
  retificacaoNaMatriz : Bool := false
  /-- a), b) i): declaration that the geometric configuration did not change (by the titular, or in a) generally). -/
  declaracaoSemAlteracaoDeConfiguracao : Bool := false
  /-- b) i): planta by a técnico habilitado. -/
  plantaPorTecnicoHabilitado : Bool := false
  /-- b) ii): planta do prédio. -/
  planta : Bool := false
  /-- b) ii): declaration of the confinantes. -/
  declaracaoDosConfinantes : Bool := false

/-- Source: DL 224/1984 [decreto] art. 28-C n.º 2 (vigor 2008-07-21). Proof of the measurement error: in a cadastral
matriz the rectification and the declaration; in a non-cadastral matriz i) planta by a técnico and the titular's
declaration, or ii) planta and the confinantes' declaration. -/
def provaDeErroDeMedicao : Matriz → Prova28C → Bool
  | .cadastral, p => p.retificacaoNaMatriz && p.declaracaoSemAlteracaoDeConfiguracao
  | .naoCadastral, p =>
      (p.plantaPorTecnicoHabilitado && p.declaracaoSemAlteracaoDeConfiguracao) || (p.planta && p.declaracaoDosConfinantes)

/-- Source: DL 224/1984 [decreto] art. 28-C n.os 1 e 2 (vigor 2008-07-21). The description may be updated when the areas
of description and title differ: within the artigo 28-A limits, if the faculty of the previous artigo was not used and
the registered owner clarifies it is a simple measurement error (n.º 1); above them, with the proof of n.º 2. -/
def atualizacaoDaDescricaoPermitida (t : TipoPredio) (areaDescricao areaTitulo : Nat) (usouFaculdadeDoArtigoAnterior
    proprietarioEsclareceErroDeMedicao : Bool) (m : Matriz) (p : Prova28C) : Bool :=
  if areaDescricao = areaTitulo then false
  else if dispensaHarmonizacao t areaDescricao areaTitulo then !usouFaculdadeDoArtigoAnterior && proprietarioEsclareceErroDeMedicao
  else provaDeErroDeMedicao m p

/-- Source: DL 224/1984 [decreto] art. 28-C n.os 3 e 4 (vigor 2008-07-21). A confinante's signature is supplied by judicial
notification if no opposition is made within 15 days; an opposition made in time is annotated to the description. -/
def assinaturaConfinanteSuprida (notificadoJudicialmente : Bool) (notificacao : Date) (oposicao : Option Date) : Bool :=
  notificadoJudicialmente &&
    (match oposicao with
     | some o => !(dentroDeDias notificacao 15 o)
     | none => true)

/-- Source: DL 224/1984 [decreto] art. 28-C n.º 4 (vigor 2008-07-21). The opposition of n.º 3 made in time is annotated. -/
def oposicaoAnotadaNaDescricao (notificacao : Date) (oposicao : Option Date) : Bool :=
  match oposicao with
  | some o => dentroDeDias notificacao 15 o
  | none => false

/-! ## Art. 31: prova da situação matricial -/

/-- Source: DL 224/1984 [decreto] art. 31 n.º 1 (vigor 2013-09-01). Proof of the matriz situation: inscription, or (if the
prédio is omitted) the declaration for inscription when due, or a pending request for alteration/rectification. -/
def provaSituacaoMatricial (inscritoNaMatriz predioOmisso declaracaoParaInscricaoFeita pedidoDeAlteracaoPendente : Bool) : Bool :=
  inscritoNaMatriz || (predioOmisso && declaracaoParaInscricaoFeita) || pedidoDeAlteracaoPendente

/-- How the proof of inscription is obtained (n.º 2). -/
inductive MeioDeProvaMatricial | acessoDiretoABaseDeDados | documentoGratuitoPedidoOficiosamente
  deriving DecidableEq, Repr

/-- Source: DL 224/1984 [decreto] art. 31 n.º 2 (vigor 2013-09-01). Direct access to the databases if possible, otherwise a
free document requested ex officio. -/
def meioDeProva (acessoDiretoPossivel : Bool) : MeioDeProvaMatricial :=
  if acessoDiretoPossivel then .acessoDiretoABaseDeDados else .documentoGratuitoPedidoOficiosamente

/-- Source: DL 224/1984 [decreto] art. 31 n.º 3 (vigor 2013-09-01). If the declaration or request was not made by the
owner or possessor, proof that the third-party interested informed the competent entities is required. -/
def exigeProvaDeConhecimentoDadoAEntidades (feitoPeloProprietarioOuPossuidor : Bool) : Bool :=
  !feitoPeloProprietarioOuPossuidor

/-- The proof of n.º 1 is dispensed for cancellations and if it was already made, before a registry
service or in the act subject to registo, «há menos de um ano».

Source: DL 224/1984 [decreto] art. 31 n.º 5 (vigor 2013-09-01);
DL 47344/1966 [anexo] art. 279 c) (vigor 1900-01-01), counted back. -/
def provaMatricialDispensada (cancelamento : Bool) (provaFeitaEm : Option Date) (hoje : Date) : Bool :=
  cancelamento ||
    (match provaFeitaEm with
     | some d => decide (mesesAntes hoje 12 < d) && decide (d ≤ hoje)
     | none => false)

/-- On 28 February 2025 a proof made on 29 February 2024 is less than a year old. -/
example :
    provaMatricialDispensada false (some ⟨2024, 2, 29⟩) ⟨2025, 2, 28⟩ = true ∧
    provaMatricialDispensada false (some ⟨2024, 2, 28⟩) ⟨2025, 2, 28⟩ = false := by decide

/-! ## Art. 38: averbamentos às descrições -/

/-- The circumstances of a request for an averbamento. -/
structure Averbamento38 where
  /-- The fact is in an official document. -/
  factoConstaDeDocumentoOficial : Bool := false
  /-- There is an owner or possessor definitively registered. -/
  haProprietarioOuPossuidorInscrito : Bool := false
  /-- The owner/possessor requests it or took part (n.º 2: took part in the titles or processes). -/
  proprietarioOuPossuidorIntervem : Bool := false
  /-- The requester is a registered interested person. -/
  requerenteInteressadoInscrito : Bool := false
  /-- The registered interested person requests it or took part (n.º 2). -/
  interessadoInscritoIntervem : Bool := false
  /-- The requester asked for judicial notification of the owner/possessor; date of the notification. -/
  notificacaoJudicialRequerida : Bool := false
  dataNotificacao : Date := ⟨1900, 1, 1⟩
  /-- Date of the owner's opposition, if any. -/
  oposicao : Option Date := none

/-- Source: DL 224/1984 [decreto] art. 38 n.os 1 e 2 (vigor 2008-07-21). An averbamento may be requested if the fact is in
an official document, or a) by or with the owner/possessor definitively registered, b) by or with a registered interested
person when there is no registered owner/possessor, c) by a registered interested person who requested the judicial
notification of the registered owner/possessor if the latter does not oppose within 15 days. -/
def averbamentoPodeSerPedido (a : Averbamento38) : Bool :=
  a.factoConstaDeDocumentoOficial ||
  (a.haProprietarioOuPossuidorInscrito && a.proprietarioOuPossuidorIntervem) ||
  (!a.haProprietarioOuPossuidorInscrito && a.requerenteInteressadoInscrito && a.interessadoInscritoIntervem) ||
  (a.haProprietarioOuPossuidorInscrito && a.requerenteInteressadoInscrito && a.notificacaoJudicialRequerida &&
    (match a.oposicao with
     | some o => !(dentroDeDias a.dataNotificacao 15 o)
     | none => true))

/-- Source: DL 224/1984 [decreto] art. 38 n.º 4 (vigor 2008-07-21). The opposition of alínea c) is annotated to the
description on the owner/possessor's request. -/
def oposicaoAnotadaAoAverbamento (a : Averbamento38) (requerimentoDoProprietario : Bool) : Bool :=
  requerimentoDoProprietario &&
    (match a.oposicao with
     | some o => dentroDeDias a.dataNotificacao 15 o
     | none => false)

/-! ## Art. 44: menções obrigatórias -/

/-- The mentions present in an act containing facts subject to registo. -/
structure Mencoes44 where
  /-- a): identity of the subjects (artigo 93 n.º 1 e)). -/
  identidadeDosSujeitos : Bool := false
  /-- b): number of the description or the mentions needed to describe the prédios. -/
  descricaoDosPredios : Bool := false
  /-- b): number, date and issuing entity (or access code) of the registo certidões presented. -/
  certidoesIndicadas : Bool := false
  /-- c): the prior registo (artigo 9 n.º 1) or the proof of urgency. -/
  registoPrevioOuUrgencia : Bool := false
  /-- g): the moment and the means of payment. -/
  momentoEMeioDePagamento : Bool := false

/-- Source: DL 224/1984 [decreto] art. 44 n.º 1 (vigor 2017-11-19). The mandatory mentions are present: a) identity; b)
description and, if any certidão was presented, its indication; c) prior registo or urgency when artigo 9 requires it; g)
payment when a sum is at stake. -/
def mencoesObrigatoriasCompletas (haCertidoesApresentadas exigeRegistoPrevio haPagamento : Bool) (m : Mencoes44) : Bool :=
  m.identidadeDosSujeitos && m.descricaoDosPredios && (!haCertidoesApresentadas || m.certidoesIndicadas) &&
  (!exigeRegistoPrevio || m.registoPrevioOuUrgencia) && (!haPagamento || m.momentoEMeioDePagamento)

/-- The document proving the matriz inscription was issued at most one year before the act.

Source: DL 224/1984 [decreto] art. 44 n.º 2 (vigor 2017-11-19); DL 47344/1966 [anexo] art. 279 c)
(vigor 1900-01-01), counted back. -/
def documentoMatricialRecente (emissao ato : Date) : Bool :=
  decide (mesesAntes ato 12 ≤ emissao) && decide (emissao ≤ ato)

/-- Act of 29 February 2028: the year before starts on 28 February 2027. -/
example :
    documentoMatricialRecente ⟨2027, 2, 28⟩ ⟨2028, 2, 29⟩ = true ∧
    documentoMatricialRecente ⟨2027, 2, 27⟩ ⟨2028, 2, 29⟩ = false := by decide

/-- Source: DL 224/1984 [decreto] art. 44 n.º 3 (vigor 2017-11-19); DL 47344/1966 [anexo] art. 279
c) (vigor 1900-01-01), counted back. The certidão that the prédio is not described was issued at
most three months before. -/
def certidaoDePredioNaoDescritoRecente (emissao ato : Date) : Bool :=
  decide (mesesAntes ato 3 ≤ emissao) && decide (emissao ≤ ato)

/-- Act on 31 May: the certidão may be of 28 February, not of the 27th. -/
example :
    certidaoDePredioNaoDescritoRecente ⟨2026, 2, 28⟩ ⟨2026, 5, 31⟩ = true ∧
    certidaoDePredioNaoDescritoRecente ⟨2026, 2, 27⟩ ⟨2026, 5, 31⟩ = false := by decide

/-- Means of payment and the details mentioned. -/
inductive Pagamento
  | numerario (moedaIndicada : Bool)
  | cheque (numeroIndicado entidadeSacadaIndicada : Bool)
  | transferencia (algumSemContaDePagamento contasIdentificadas identificadorUnicoIndicado : Bool)

/-- Source: DL 224/1984 [decreto] art. 44 n.º 5 (vigor 2017-11-19). When payment is made before or at the act, the
instrument states: for cash the currency; for a cheque its number and the drawee; for a transfer the accounts and
payment-service providers, or, if one party has no payment account, the unique identifier or instrument and its issuer. -/
def pagamentoConsignadoNoInstrumento (antesOuNoAto : Bool) : Pagamento → Bool
  | p =>
    !antesOuNoAto ||
      (match p with
       | .numerario m => m
       | .cheque n e => n && e
       | .transferencia semConta contas ident => if semConta then ident else contas)

/-! ## Art. 57: cancelamento de hipoteca para garantia de pensões -/

/-- Source: DL 224/1984 [decreto] art. 57 (vigor 1900-01-01). The mortgage is cancelled with the death certificate and one
of: a) receipts for the pensions of the five years before death, b) declaration of the heirs that no pension is owed, c)
court certificate that no collection case was distributed in the last decade, if the pensionist died more than 5 years
ago. -/
def hipotecaPensoesCancelavel (certidaoDeObito recibosCincoAnos declaracaoHerdeiros certidaoTribunal : Bool)
    (morte hoje : Date) : Bool :=
  certidaoDeObito && (recibosCincoAnos || declaracaoHerdeiros || (certidaoTribunal && decorrido morte 60 hoje))

/-! ## Art. 71: despachos de recusa e provisoriedade -/

/-- Alíneas of artigo 92 n.º 1 (no `o`, revoked; no `k`). -/
inductive Alinea92N1
  | a | b | c | d | e | f | g | h | i | j | l | m | n | p
  deriving DecidableEq, Repr

/-- Alíneas of artigo 92 n.º 2. -/
inductive Alinea92N2 | a | b | c | d
  deriving DecidableEq, Repr

/-- Source: DL 224/1984 [decreto] art. 71 n.º 1 (vigor 2008-07-21). The despacho of refusal or of provisoriedade por
dúvidas is notified to the apresentante within two days after it. -/
def limiteNotificacaoDespacho (despacho : Date) : Date := despacho.addDays 2

/-- Source: DL 224/1984 [decreto] art. 71 n.º 2 (vigor 2008-07-21). The qualification as provisional by nature is notified
within the same period, except when it falls under artigo 92 n.º 1 a), g) or i). -/
def qualificacaoProvisoriaDeveSerNotificada (alinea : Option Alinea92N1) : Bool :=
  match alinea with
  | some .a | some .g | some .i => false
  | _ => true

/-! ## Art. 73: suprimento de deficiências -/

/-- Source: DL 224/1984 [decreto] art. 73 n.º 2 (vigor 1900-01-01). The interested person is asked to supply a deficiency
only if it does not involve a new request and is not a ground of refusal under artigo 69 n.º 1 c) to e); the period is
five days from the communication. -/
def deveComunicarDeficiencia (novoPedidoDeRegisto motivoDeRecusaCaE : Bool) : Bool :=
  !novoPedidoDeRegisto && !motivoDeRecusaCaE

/-- Source: DL 224/1984 [decreto] art. 73 n.º 2 (vigor 1900-01-01). Last day to supply: five days after the communication. -/
def limiteSuprimento (comunicacao : Date) : Date := comunicacao.addDays 5

/-- Outcome of the suprimento procedure. -/
inductive Desfecho73 | lavrado | provisorioOuRecusado | aguardaDocumentos
  deriving DecidableEq, Repr

/-- Source: DL 224/1984 [decreto] art. 73 n.os 2, 3 e 6 (vigor 1900-01-01). If the deficiency is not supplied the registo is
provisional or refused, unless it is the omission of public-entity documents that cannot be obtained and the interested
person asked in time that the service obtain them; then it waits until the documents arrive (lavrado) or until the n.º 6
limit passes (provisional or refused). -/
def desfecho73 (deficienciaSuprida omissaoDeDocumentosPublicos pedidoDeObtencaoNoPrazo documentosRecebidos
    limiteDoN6Ultrapassado : Bool) : Desfecho73 :=
  if deficienciaSuprida then .lavrado
  else if omissaoDeDocumentosPublicos && pedidoDeObtencaoNoPrazo then
    (if documentosRecebidos then .lavrado
     else if limiteDoN6Ultrapassado then .provisorioOuRecusado else .aguardaDocumentos)
  else .provisorioOuRecusado

/-- Source: DL 224/1984 [decreto] art. 73 n.º 6 (vigor 1900-01-01). The documents must arrive by the end of the longest
issuing period of the documents requested plus three days (counted from the request, in days). -/
def limiteDocumentosPedidos (pedido : Date) (prazoMaisLongoDeEmissaoDias : Nat) : Date :=
  pedido.addDays (prazoMaisLongoDeEmissaoDias + 3)

/-- A moment: date and, if the title states it, the hour (minutes since midnight). -/
structure Instante where
  data : Date
  hora : Option Nat := none

/-- Source: DL 224/1984 [decreto] art. 73 n.º 7 (vigor 1900-01-01). A missing title that is a ground of refusal may be
supplied if the fact is earlier than the presentation: by date, or, on the same date, by hour if the title mentions the
hour at which it was signed or concluded. -/
def faltaDeTituloSuprivel (facto apresentacao : Instante) : Bool :=
  decide (facto.data < apresentacao.data) ||
    (decide (facto.data = apresentacao.data) &&
      (match facto.hora, apresentacao.hora with
       | some hf, some ha => decide (hf < ha)
       | _, _ => false))

/-- Source: DL 224/1984 [decreto] art. 73 n.º 9 (vigor 1900-01-01). The suprimento under n.os 2, 3 and 7 depends on the
sums due having been delivered. -/
def suprimentoPermitido (quantiasEntregues : Bool) : Bool := quantiasEntregues

/-! ## Art. 75: prazo e ordem dos registos -/

/-- Source: DL 224/1984 [decreto] art. 75 n.os 1 e 3 (vigor 2008-07-21). Last day to make the registo: 10 days after
the presentation (days counted continuously), or, in urgent cases, one business day in the calendar `c`. -/
def limiteDoRegisto (c : Law.Prazos.Cal) (apresentacao : Date) (urgente : Bool) : Date :=
  if urgente then Date.ofDays (Law.Prazos.addC c.biz apresentacao.toDays 1) else apresentacao.addDays 10

/-- A request awaiting its registo. -/
structure Pedido75 where
  /-- Position in the diário (smaller is earlier). -/
  posicao : Nat
  ficha : Nat
  urgente : Bool := false
  /-- n.º 5: the registo is subject to suprimento de deficiências. -/
  emSuprimento : Bool := false
  /-- n.º 4: positions of the requests it depends on. -/
  dependeDe : List Nat := []

/-- Source: DL 224/1984 [decreto] art. 75 n.os 1 a 5 (vigor 2008-07-21). Whether `x` may be registered before `y`: on the
same ficha by order of presentation (n.º 2, which prevails over n.os 3 and 5); a registo that depends on the other goes
after it (n.º 4); otherwise by order in the diário, except that urgent registos (n.º 3) and those under suprimento
(n.º 5) are not bound by it. -/
def podeFazerAntes (x y : Pedido75) : Bool :=
  if x.ficha = y.ficha then decide (x.posicao < y.posicao)
  else if y.posicao ∈ x.dependeDe then false
  else if x.posicao ∈ y.dependeDe then true
  else decide (x.posicao < y.posicao) || x.urgente || x.emSuprimento

/-- On the same ficha, urgency and suprimento never reverse the order of presentation. -/
theorem mesma_ficha_ordem_de_apresentacao (x y : Pedido75) (h : x.ficha = y.ficha) :
    podeFazerAntes x y = true → ¬ podeFazerAntes y x = true := by
  unfold podeFazerAntes
  simp [h]
  omega

/-! ## Art. 78: suprimento da falta de assinatura -/

/-- Outcome of the check of an unsigned registo. -/
inductive Seguimento78
  | assinadoComAnotacaoDoSuprimento | insupravelNotificado | pedirCertidoesGratuitas | pedirDocumentosAoInteressado
  deriving DecidableEq, Repr

/-- Source: DL 224/1984 [decreto] art. 78 n.os 2 a 4 (vigor 2008-07-21). If the documents are not on file and cannot be
obtained by direct access, free certidões are requested; if the proof is still insufficient the interested person is asked
for the documents; if it could be made the registo is signed with an annotation, otherwise the lack is recorded as
insuprível and the holder notified. -/
def seguimentoDoRegistoSemAssinatura (documentosArquivados acessoDiretoPossivel provaObtida provaSuficiente
    podiaSerEfetuado : Bool) : Seguimento78 :=
  if !documentosArquivados && !acessoDiretoPossivel && !provaObtida then .pedirCertidoesGratuitas
  else if !provaSuficiente then .pedirDocumentosAoInteressado
  else if podiaSerEfetuado then .assinadoComAnotacaoDoSuprimento
  else .insupravelNotificado

/-- Source: DL 224/1984 [decreto] art. 78 n.º 3 (vigor 2008-07-21). The interested person has 30 days to add the documents. -/
def limiteJuncaoDeDocumentos (pedido : Date) : Date := pedido.addDays 30

/-! ## Art. 92: provisoriedade por natureza -/

/-- A ground of provisoriedade por natureza. -/
inductive Fundamento92
  | n1 (a : Alinea92N1)
  | n2 (a : Alinea92N2)
  deriving DecidableEq, Repr

/-- How long a provisional registo remains in force. -/
inductive Vigencia
  | meses (n : Nat)
  | semPrazoDeCaducidade
  | enquantoDuraOutroRegisto
  | enquantoPendenteRecurso
  deriving DecidableEq, Repr

/-- Source: DL 224/1984 [decreto] art. 92 n.os 3, 5, 6, 9, 11 e 12 (vigor 2013-09-01). Vigência by ground: no deadline for
n.º 1 a) and j) to n) (n.º 11); five years for n.º 1 b) to e) and n.º 2 c) (n.º 3) and six years for n.º 1 p) (n.º 12), both
only if not also provisional on another ground (then `outroFundamento` prevails); one year for n.º 2 a) (n.º 5); the life of
the registo it depends on or collides with for n.º 2 b) (n.º 6); while the appeal is pending or its period runs for n.º 2 d)
(n.º 9); the other alíneas (f, g, h, i) have the general 6 months of artigo 11 n.º 3. -/
def vigenciaDoFundamento (outroFundamento : Option Vigencia) : Fundamento92 → Vigencia
  | .n1 .a | .n1 .j | .n1 .l | .n1 .m | .n1 .n => .semPrazoDeCaducidade
  | .n1 .b | .n1 .c | .n1 .d | .n1 .e => outroFundamento.getD (.meses 60)
  | .n1 .p => outroFundamento.getD (.meses 72)
  | .n1 .f | .n1 .g | .n1 .h | .n1 .i => .meses 6
  | .n2 .a => .meses 12
  | .n2 .b => .enquantoDuraOutroRegisto
  | .n2 .c => outroFundamento.getD (.meses 60)
  | .n2 .d => .enquantoPendenteRecurso

/-- Source: DL 224/1984 [decreto] art. 92 n.º 3 (vigor 2013-09-01); DL 47344/1966 [anexo] art. 279
c) (vigor 1900-01-01), counted back. The renewal of a five-year provisoriedade needs a document
proving that the reason subsists, issued at most six months before the end of the period. -/
def documentoDeRenovacaoValidoN3 (fimDoPrazo emissao : Date) : Bool :=
  decide (mesesAntes fimDoPrazo 6 ≤ emissao) && decide (emissao ≤ fimDoPrazo)

/-- Period ending on 31 August: the document may be of 28 February, not of the 27th. -/
example :
    documentoDeRenovacaoValidoN3 ⟨2026, 8, 31⟩ ⟨2026, 2, 28⟩ = true ∧
    documentoDeRenovacaoValidoN3 ⟨2026, 8, 31⟩ ⟨2026, 2, 27⟩ = false := by decide

/-- Source: DL 224/1984 [decreto] art. 92 n.º 12 (vigor 2013-09-01). The same for the six-year period of alínea p): the
document is issued at most 180 days before the end. -/
def documentoDeRenovacaoValidoN12 (fimDoPrazo emissao : Date) : Bool :=
  decide (emissao ≤ fimDoPrazo) && dentroDeDias emissao 180 fimDoPrazo

/-- Source: DL 224/1984 [decreto] art. 92 n.º 12 (vigor 2013-09-01). Renewal of alínea p) is for periods of three years. -/
def novoFimN12 (fimDoPrazo : Date) : Date := addMonths fimDoPrazo 36

/-- Source: DL 224/1984 [decreto] art. 92 n.º 3 (vigor 2013-09-01). Renewal of the five-year period is for equal periods. -/
def novoFimN3 (fimDoPrazo : Date) : Date := addMonths fimDoPrazo 60

/-- Source: DL 224/1984 [decreto] art. 92 n.º 4 (vigor 2013-09-01). The registo of alínea g) based on a contrato-promessa is
renewable by periods of six months up to one year after the term fixed for the main contract, with a document proving the
parties' consent. -/
def renovacaoDePromessaPermitida (novoFim termoFixadoParaContratoPrometido : Date) (consentimentoDasPartesProvado : Bool) : Bool :=
  consentimentoDasPartesProvado && dentroDeMeses termoFixadoParaContratoPrometido 12 novoFim

/-- Source: DL 224/1984 [decreto] art. 92 n.º 5 (vigor 2013-09-01). The registo of n.º 2 a) lapses if the declarative action
is not both proposed and registered within 30 days of the notification of the declaration. -/
def penhoraProvisoriaCaducaPorFaltaDeAcao (notificacao : Date)
    (acaoProposta acaoRegistada : Option Date) (hoje : Date) : Bool :=
  acaoOuRegistoEmFalta (notificacao.addDays 30) hoje acaoProposta acaoRegistada

/-- The 30 days end on a holiday, 25 April 2025. With nothing done, the registo lapses on Sunday the
27th, after the last day to propose the action. -/
example : [26, 27].map (fun d => penhoraProvisoriaCaducaPorFaltaDeAcao ⟨2025, 3, 26⟩ none none
    ⟨2025, 4, d⟩) = [false, true] := by
  decide +kernel

/-- Relation between a provisional registo and another one (n.os 6 to 8). -/
inductive Relacao92 | dependente | incompativel
  deriving DecidableEq, Repr

/-- Effect on another registo. -/
inductive Efeito92 | convertidoOficiosamente | caduca
  deriving DecidableEq, Repr

/-- Source: DL 224/1984 [decreto] art. 92 n.os 7 e 8 (vigor 2013-09-01). On conversion of the provisional registo into
definitive: the dependent registos are converted ex officio and the incompatible ones lapse; on its cancellation or lapse the
incompatible one is converted ex officio (and, symmetrically, the dependent ones are not converted by this rule: `none`). -/
def efeitoDaConversao : Relacao92 → Efeito92
  | .dependente => .convertidoOficiosamente
  | .incompativel => .caduca

/-- Source: DL 224/1984 [decreto] art. 92 n.º 8 (vigor 2013-09-01). On cancellation or lapse of the provisional registo the
incompatible inscription is converted ex officio. -/
def efeitoDoCancelamentoOuCaducidade : Relacao92 → Option Efeito92
  | .incompativel => some .convertidoOficiosamente
  | .dependente => none

/-! ## Art. 97: hipoteca legal por tornas ou legados -/

/-- Source: DL 224/1984 [decreto] art. 97 n.os 2 e 3 (vigor 2008-07-21). The legal mortgage for tornas or legacies is not
registered if the amount is below `limite` (5 000 €, updatable by artigo 12 n.º 2), or, whatever the amount, if 10 years have
run since the credits became due and the creditors are not incapable; capacity is presumed unless the documents show
otherwise. -/
def hipotecaLegalNaoInscrita (limite valor : Cents) (exigivelDesde hoje : Date) (documentosMostramIncapacidade : Bool) : Bool :=
  decide (valor < limite) || (decorrido exigivelDesde 120 hoje && !documentosMostramIncapacidade)

/-- Source: DL 224/1984 [decreto] art. 97 n.º 4 (vigor 2008-07-21). A quittance signed by the creditor is formally
sufficient to prove the extinction of the debts of tornas or legacies if it states the number, date and issuing entity of
the identity document. -/
def quitacaoFormalmenteSuficiente (assinadaPeloCredor numeroDataEntidadeIndicados : Bool) : Bool :=
  assinadaPeloCredor && numeroDataEntidadeIndicados

/-- Below the limit the hipoteca legal is not registered, whatever the creditors' capacity and the time elapsed. -/
theorem hipoteca_legal_abaixo_do_limite (limite valor : Cents) (h : valor < limite) (d hoje : Date) (b : Bool) :
    hipotecaLegalNaoInscrita limite valor d hoje b = true := by
  simp [hipotecaLegalNaoInscrita, h]

/-! ## Art. 110: certidões -/

/-- Source: DL 224/1984 [decreto] art. 110 n.º 2 (vigor 2012-10-10). A certidão is valid six months, and each revalidation
(if the information is still current) extends it by six months. -/
def fimDeValidadeDaCertidao (emissao : Date) (revalidacoes : Nat) : Date := addMonths emissao (6 * (revalidacoes + 1))

/-- Source: DL 224/1984 [decreto] art. 110 n.os 2 e 6 (vigor 2012-10-10). The certidão is valid at `hoje`. -/
def certidaoValida (emissao : Date) (revalidacoes : Nat) (hoje : Date) : Bool :=
  decide (emissao ≤ hoje) && decide (hoje ≤ fimDeValidadeDaCertidao emissao revalidacoes)

/-- Source: DL 224/1984 [decreto] art. 110 n.º 6 (vigor 2012-10-10). Per registo process the online information service is
free for three months, unless the applicant opts for a free uncertified copy of the registos made. -/
def servicoOnlineGratuito (inicio hoje : Date) (optouPorCopiaNaoCertificada : Bool) : Bool :=
  !optouPorCopiaNaoCertificada && decide (inicio ≤ hoje) && dentroDeMeses inicio 3 hoje

/-! ## Art. 113: emissão ou recusa de certidões -/

/-- Source: DL 224/1984 [decreto] art. 113 n.os 1 e 2 (vigor 2008-07-21). Last day to issue: immediately (the day of the
request, or the initial term stated in it); a negative certidão at most one business day after the request. -/
def limiteDeEmissao (c : Law.Prazos.Cal) (pedido : Date) (termoInicialPedido : Option Date) (negativa : Bool) : Date :=
  if negativa then Date.ofDays (Law.Prazos.addC c.biz pedido.toDays 1) else termoInicialPedido.getD pedido

/-- Source: DL 224/1984 [decreto] art. 113 n.º 3 (vigor 2008-07-21). Issue must be refused if the request lacks the
elements of artigo 111 n.os 4 to 6 or the prédio is not subject to registo (without prejudice to other legal grounds). -/
def deveRecusarCertidao (faltamElementosDoPedido predioNaoSujeitoARegisto outroFundamentoLegal : Bool) : Bool :=
  faltamElementosDoPedido || predioNaoSujeitoARegisto || outroFundamentoLegal

/-! ## Art. 117-F: indeferimento liminar e aperfeiçoamento -/

/-- Source: DL 224/1984 [decreto] art. 117-F n.os 1 e 2 (vigor 2008-07-21). A request that is manifestly unfounded may be
rejected at once by reasoned order. -/
def podeSerIndeferidoLiminarmente (manifestamenteImprocedente : Bool) : Bool := manifestamenteImprocedente

/-- Source: DL 224/1984 [decreto] art. 117-F n.os 2 e 3 (vigor 2008-07-21). The applicant is invited to complete the file
within 10 days when documents proving the facts are missing (a) or the prédio's identification elements are missing (b),
unless the service can obtain them from the databases or otherwise. -/
def justificanteConvidadoAAperfeicoar (faltamDocumentosComprovativos faltamElementosDeIdentificacaoDoPredio
    servicoPodeObterOuSuprir : Bool) : Bool :=
  (faltamDocumentosComprovativos || faltamElementosDeIdentificacaoDoPredio) && !servicoPodeObterOuSuprir

/-- Source: DL 224/1984 [decreto] art. 117-F n.º 2 (vigor 2008-07-21). Last day to complete: 10 days after the invitation. -/
def limiteAperfeicoamento (convite : Date) : Date := convite.addDays 10

/-- Outcome of an impugnation of the liminar rejection. -/
inductive DestinoDaImpugnacao | decisaoReparadaEProsseguimento | processoFindo | remetidoAoTribunal
  deriving DecidableEq, Repr

/-- Source: DL 224/1984 [decreto] art. 117-F n.os 5, 7 e 8 (vigor 2008-07-21). If the decision is repaired the process
continues; otherwise, if there is opposition to the request the process is declared ended (artigo 117-H n.º 2), and if not it
is sent to court to decide the impugnation. -/
def destinoDaImpugnacao (decisaoReparada haOposicaoAoPedido : Bool) : DestinoDaImpugnacao :=
  if decisaoReparada then .decisaoReparadaEProsseguimento
  else if haOposicaoAoPedido then .processoFindo else .remetidoAoTribunal

/-! ## Art. 117-G: notificação dos interessados -/

/-- How the holder of the last inscription is notified. -/
inductive Notificacao117G
  | nenhuma
  | titularNosTermosGerais
  | titularPorEdital
  | herdeirosPorEdital
  deriving DecidableEq, Repr

/-- Source: DL 224/1984 [decreto] art. 117-G n.º 2 (vigor 2008-07-21). For a justification to resume or establish a new
trato sucessivo, the holder of the last inscription is notified when there is no title in which he took part: by edital if he
is absent in unknown place, or his heirs (without habilitação) by edital if he died; otherwise generally (n.º 3). -/
def notificadoDoUltimoTitular (reatamentoOuNovoTrato faltaDeTituloComIntervencaoDele ausenteEmParteIncerta faleceu : Bool) :
    Notificacao117G :=
  if !(reatamentoOuNovoTrato && faltaDeTituloComIntervencaoDele) then .nenhuma
  else if faleceu then .herdeirosPorEdital
  else if ausenteEmParteIncerta then .titularPorEdital
  else .titularNosTermosGerais

/-- Source: DL 224/1984 [decreto] art. 117-G n.os 6 e 7 (vigor 2008-07-21). An edital is regular if posted for 30 days at the
registry service and at the junta de freguesia of the prédio, and (when justified) at the junta of the last known residence,
and also published on the Internet. -/
def editalRegular (diasAfixado : Nat) (noServicoDeRegisto naJuntaDoPredio justificaJuntaDaResidencia naJuntaDaResidencia
    publicadoNaInternet : Bool) : Bool :=
  decide (30 ≤ diasAfixado) && noServicoDeRegisto && naJuntaDoPredio && (!justificaJuntaDaResidencia || naJuntaDaResidencia) &&
    publicadoNaInternet

/-! ## Art. 117-H: instrução, decisão e publicação -/

/-- Source: DL 224/1984 [decreto] art. 117-H n.º 1 (vigor 2008-07-21). Last day to oppose: 10 days after the end of the
notification period. -/
def limiteDeOposicao (fimDoPrazoDaNotificacao : Date) : Date := fimDoPrazoDaNotificacao.addDays 10

/-- Phase after the opposition period. -/
inductive Fase117H | processoFindoMeiosJudiciais | instrucaoComTestemunhas
  deriving DecidableEq, Repr

/-- Source: DL 224/1984 [decreto] art. 117-H n.os 2 e 3 (vigor 2008-07-21). With opposition the process ends and the
interested persons are sent to the courts; without it the witnesses are heard. -/
def faseAposOposicao (houveOposicao : Bool) : Fase117H :=
  if houveOposicao then .processoFindoMeiosJudiciais else .instrucaoComTestemunhas

/-- Source: DL 224/1984 [decreto] art. 117-H n.os 4 e 5 (vigor 2008-07-21). The decision is given within 10 days after the
end of the instruction and the interested persons are notified within five days of it. -/
def limiteDecisao (conclusaoInstrucao : Date) : Date := conclusaoInstrucao.addDays 10

/-- Source: DL 224/1984 [decreto] art. 117-H n.º 5 (vigor 2008-07-21). Last day to notify the decision: five days after it. -/
def limiteNotificacaoDaDecisao (decisao : Date) : Date := decisao.addDays 5

end Law.Acts.DL_224_1984.P001
