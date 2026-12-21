import Law.Common
import Law.Prazos.Counting

/-!
# Lei 9-C/2026 (regime excecional pós-tempestade Kristin), articles 3-7, 9, 11, 13, 15-17, 17-B, 17-C, 17-E, 20

## Articles formalized
* 20 (vigência): published 2026-03-12, in force the next day, effects from 2026-01-28, ceases one year after entry
  into force, saving art. 3 n.º 1.
* 3 (expropriação urgentíssima): the eligibility conditions of n.º 1 (necessity for rehabilitation, trigger within one
  month of entry into force, indispensability or imperious public need) and the n.º 2 duty to inform the tutela.
* 4 (património cultural): binding prior opinion in 15 days for classified buildings; 10-day prior information for
  buildings in classification and for protection zones; which technician signs the projects.
* 5, 7 n.º 2, 17-B n.º 2 (comunicação prévia com prazo): works / use / ETAM may start 10 days after submission.
* 6 (abate de árvores): when Lei 59/2021 is disapplied (n.º 1), when the art. 14 n.º 1 authorization is dispensed
  (n.º 2), and the 2026-12-31 inventory deadline (n.º 3).
* 7 (domínio público): which control applies to a temporary occupation (none / comunicação prévia / title).
* 9 (coimas): both limits of the applicable frame raised by 25 %.
* 11 (produto das coimas): 60 % State, 40 % inspecting entity.
* 13 (crimes CP 256, 257, 348-A): limits raised by one third, or by one half for a dirigente with decision power.
* 15 (gestão florestal): owner communication by 2026-03-25 (with proof of ownership), transmission by the autarquia
  by 2026-03-31, start of operations by 2026-06-01, ICNF authorization from 2026-04-01 with tacit approval in 15 days.
* 16 (procedimento): who may act, the 15-day posting, exclusion of opposed parcels, choice of procedure.
* 17 (execução): 2 working days to report missing timber, pro-rata compensation, unconditioned 5-year claim, priority.
* 17-B, 17-C, 17-E (ETAM): content of the comunicação prévia, safety requirements and the equated contraordenação,
  closure duties and 5-day notice.

## Modelling choices and readings
* Dates are `Law.Date`; calendar-day periods are added continuously on `Date.toDays` (the act does not say which
  counting regime applies). Art. 17 n.º 1 "dois dias úteis" uses `Cal.biz` from `Law.Prazos`.
* Entry into force is the day after publication (2026-03-13). Art. 20 n.º 2's one-year term is modelled as ending on
  the anniversary 2027-03-13, exclusive; whether that day is still included is not settled here.
* Art. 3 n.º 1 "no prazo de um mês após a entrada em vigor": last day 2026-04-13 (same day of the following month).
* Judgment facts (indispensability, imperious need, "urgência absolutamente inadiável", "período mínimo necessário",
  connection to the reconstruction procedures, fire danger level) are `Bool` inputs.
* Penalty arithmetic is exact: coima limits (art. 9) and the coima split (art. 11) are returned in hundredths of a
  cent; criminal limits (art. 13) in sixths of the base unit (third and half both exact). The act does not round.
* Art. 13 n.º 2 is read as replacing the one-third aggravation by one half (not cumulative) and as requiring the
  n.º 1 conditions ("para efeito do número anterior").
* Art. 17 n.º 1: the pro-rata compensation is (contract value) × (missing / existing at the proposal); the contract
  sets the terms, so this is the default proportional rule.
* Art. 17 n.º 4: the five-year claim period has no stated start; the start is a parameter.

## Findings
* `excluded_zone_less_control`, `military_dry_land_no_title`: depends on the reading. By art. 7 n.º
  1 the temporary occupation «não depende de obtenção de qualquer título de utilização privativa»,
  by n.º 2 the private use of the hydric domain «fica sujeita a comunicação prévia com prazo», and
  by n.º 3 «O disposto no número anterior não se aplica ao domínio público militar e às zonas
  especiais de proteção de estabelecimentos prisionais».
  - n.º 3 only sets n.º 2 aside: those zones stay under n.º 1, with no title, and where they overlap
    the hydric domain there is not even the prior communication, so they have less control than the
    ordinary hydric domain;
  - n.º 3 takes those zones out of the simplified regime, and the general one, which requires a
    title, applies: they have more control. No defect.
* `opposing_owner_excluded_from_concurso`: depends on the reading. By art. 16 n.º 1, «Caso o
  proprietário se oponha ou não comunique a intenção de executar» the operations, ICNF or the OIGP
  may carry them out; by n.º 3, «As oposições apresentadas pelos proprietários determinam a exclusão
  da respetiva parcela do concurso».
  - If the opposition of n.º 3 is open to every owner, including those already in n.º 1, an owner
    who opposes again takes the parcel out of the concurso, and the intervention that n.º 1 allows
    can only go ahead outside it.
  - If n.º 1 is about opposing the execution and n.º 3 about opposing the concurso, or if the
    exclusion only takes the parcel out of the concurso and leaves the power of n.º 1 as it is, the
    two numbers deal with different things. No defect. No theorem encodes this reading.

## Notes
* Art. 9 has no temporal condition, while art. 13 requires facts during the vigência of this law; with art. 20 n.º 1
  (effects from 2026-01-28) art. 9 could be read as aggravating coimas for facts of 2026-01-28..2026-03-12. RGCO
  (DL 433/1982 art. 3 n.º 1, read from the DB) fixes the punishment by the law in force at the time of the fact, which
  resolves this against retroactivity; noted, not a finding (`art13_never_before_entry`, `art9_window_nonempty`).
* Art. 17 n.º 4's five-year claim necessarily outlasts the one-year vigência of art. 20 n.º 2, which saves only
  art. 3 n.º 1 (`claim_outlasts_vigencia`); survival rests on general principles for constituted rights.
* Art. 6 n.º 2's condition (felling by municipal civil protection) is redundant whenever n.º 1 already disapplies Lei
  59/2021 (`art6_n2_condition_moot_under_n1`); n.º 3 only covers fellings under n.º 2.
* Art. 15 n.º 3 leaves owners 12 days after entry into force (`owner_window_days`); art. 17-C n.º 4 equates only the
  breach of n.º 1 (distances), not of n.º 2 (first-intervention means).

## Left out
Art. 4 n.º 2/5 beyond which technician signs; art. 15 n.ºs 2 and 4 and art. 16 n.ºs 6-7 (organisational duties);
art. 16 n.º 4 and art. 17 n.ºs 3 and 5 (remissions to the CCP, a portaria and a future law); the frame of DL 82/2021
art. 72 and the distances of its art. 47 (not read; parameters).
-/

namespace Law.Acts.Lei_9_C_2026.P007

open Law Law.Prazos

theorem date_le_iff (a b : Date) : a ≤ b ↔ a.key ≤ b.key := Iff.rfl
theorem date_lt_iff (a b : Date) : a < b ↔ a.key < b.key := Iff.rfl

/-- `start` plus `k` calendar days has elapsed by `d` (continuous counting on day numbers). -/
def elapsed (start d : Date) (k : Nat) : Bool := decide (start.toDays + k ≤ d.toDays)

/-! ## Article 20 — vigência -/

/-- Source: Lei 9-C/2026 [corpo] art. 20 n.º 1 (vigor 1900-01-01). Publication date (DR n.º 50/2026, 2026-03-12). -/
def publicacao : Date := ⟨2026, 3, 12⟩

/-- Source: Lei 9-C/2026 [corpo] art. 20 n.º 1 (vigor 1900-01-01). Entry into force: the day after publication. -/
def entradaEmVigor : Date := ⟨2026, 3, 13⟩

/-- Source: Lei 9-C/2026 [corpo] art. 20 n.º 1 (vigor 1900-01-01). Effects produced from 2026-01-28. -/
def producaoEfeitos : Date := ⟨2026, 1, 28⟩

/-- Source: Lei 9-C/2026 [corpo] art. 20 n.º 2 (vigor 1900-01-01). Cessation one year after entry into force. -/
def fimVigencia : Date := ⟨2027, 3, 13⟩

/-- Source: Lei 9-C/2026 [corpo] art. 20 n.º 2 (vigor 1900-01-01). The law is in force on `d` (end exclusive). -/
def emVigor (d : Date) : Bool := decide (entradaEmVigor ≤ d) && decide (d < fimVigencia)

theorem entrada_is_day_after_publication : entradaEmVigor = publicacao.addDays 1 := by decide +kernel
theorem fim_is_anniversary :
    fimVigencia = ⟨entradaEmVigor.y + 1, entradaEmVigor.m, entradaEmVigor.d⟩ := by decide

/-- Effects start 44 days before entry into force (retroactive window 2026-01-28 .. 2026-03-12). -/
theorem retroactive_window : producaoEfeitos.toDays + 44 = entradaEmVigor.toDays := by decide

/-! ## Article 3 — expropriação urgentíssima -/

/-- Source: Lei 9-C/2026 [corpo] art. 3 n.º 1 (vigor 1900-01-01). Last day to trigger: one month after entry. -/
def prazoExpropriacao : Date := ⟨2026, 4, 13⟩

structure Expropriacao where
  /-- property needed to rehabilitate / rebuild infrastructure or equipment in the affected areas -/
  necessariaReabilitacao : Bool
  /-- date the procedure was triggered -/
  desencadeada : Date
  indispensavelSalvaguarda : Bool
  imperiosaNecessidadePublica : Bool

/-- Source: Lei 9-C/2026 [corpo] art. 3 n.º 1 (vigor 1900-01-01). Declared of public utility and urgentíssima. -/
def urgentissima (e : Expropriacao) : Bool :=
  e.necessariaReabilitacao && decide (e.desencadeada ≤ prazoExpropriacao) &&
    (e.indispensavelSalvaguarda || e.imperiosaNecessidadePublica)

/-- Source: Lei 9-C/2026 [corpo] art. 3 n.º 2 (vigor 1900-01-01). An entity using the procedure must inform its
sectoral tutela. -/
def cumpreDeverInformar (usouProcedimento informouTutela : Bool) : Bool := !usouProcedimento || informouTutela

/-- The trigger deadline falls well inside the one-year vigência: art. 20 n.º 2's saving clause can matter only
for procedures still running after cessation. -/
theorem prazoExpropriacao_in_force : emVigor prazoExpropriacao = true := by decide

theorem late_trigger_not_urgentissima (e : Expropriacao) (h : prazoExpropriacao < e.desencadeada) :
    urgentissima e = false := by
  have : ¬ e.desencadeada ≤ prazoExpropriacao := by
    simp only [date_le_iff, date_lt_iff, Date.key, prazoExpropriacao] at *; omega
  simp [urgentissima, this]

/-! ## Article 4 — património cultural -/

inductive Estatuto | classificado | emViasClassificacao | zonaProtecao | nenhum
  deriving DecidableEq, Repr

inductive ControloPatrimonio
  | parecerVinculativo (prazoEmissaoDias : Nat)
  | informacaoPrevia (antecedenciaDias : Nat)
  | nenhum
  deriving DecidableEq, Repr

/-- Source: Lei 9-C/2026 [corpo] art. 4 n.ºs 1, 3, 4 (vigor 1900-01-01). Control by the cultural-heritage
administration over reconstruction/conservation works on damaged property. -/
def controloObra : Estatuto → ControloPatrimonio
  | .classificado => .parecerVinculativo 15
  | .emViasClassificacao => .informacaoPrevia 10
  | .zonaProtecao => .informacaoPrevia 10
  | .nenhum => .nenhum

inductive Tecnico | qualificacaoLegalmenteReconhecida | legalmenteHabilitado
  deriving DecidableEq, Repr

/-- Source: Lei 9-C/2026 [corpo] art. 4 n.ºs 2, 5 (vigor 1900-01-01). Technician who prepares and signs the
studies and projects. -/
def tecnicoExigido : Estatuto → Option Tecnico
  | .classificado => some .qualificacaoLegalmenteReconhecida
  | .emViasClassificacao | .zonaProtecao => some .legalmenteHabilitado
  | .nenhum => none

/-- Source: Lei 9-C/2026 [corpo] art. 4 n.ºs 3, 4 (vigor 1900-01-01). Information given at least 10 days before
the planned start of works. -/
def informacaoAtempada (informada inicioPrevisto : Date) : Bool := elapsed informada inicioPrevisto 10

/-! ## Comunicação prévia com prazo — articles 5, 7 n.º 2, 17-B n.º 2 -/

/-- Source: Lei 9-C/2026 [corpo] art. 5 n.ºs 1, 2 (vigor 1900-01-01). Works in private plots of beds/banks of
waters need no authorization; they may start 10 days after submitting the comunicação prévia. -/
def obraLeitoPodeIniciar (submissao inicio : Date) : Bool := elapsed submissao inicio 10

/-- Source: Lei 9-C/2026 [corpo] art. 17-B n.ºs 1, 2 (vigor 2026-06-27). An ETAM may be created 10 days after
submitting the comunicação prévia to the câmara municipal and the ICNF. -/
def etamPodeSerCriado (submissao criacao : Date) : Bool := elapsed submissao criacao 10

/-! ## Article 6 — abate de espécies arbóreas -/

inductive Titularidade | dominioPublicoMunicipal | dominioPrivadoMunicipal | patrimonioEstado | outro
  deriving DecidableEq, Repr

structure Abate where
  titularidade : Titularidade
  noAmbitoTerritorial : Bool
  fitossanitario : Bool
  riscoIncendio : Bool
  desobstrucaoVias : Bool
  perigoEfetivoIminente : Bool
  especialProtecao : Bool
  porProtecaoCivilMunicipal : Bool

/-- Source: Lei 9-C/2026 [corpo] art. 6 n.º 1 (vigor 1900-01-01). Lei 59/2021 disapplied, all formalities dispensed. -/
def lei59Afastada (a : Abate) : Bool :=
  a.titularidade != .outro && a.noAmbitoTerritorial &&
    (a.fitossanitario || a.riscoIncendio || a.desobstrucaoVias || a.perigoEfetivoIminente)

/-- Source: Lei 9-C/2026 [corpo] art. 6 n.º 2 (vigor 1900-01-01). Specially protected species: authorization of
Lei 59/2021 art. 14 n.º 1 dispensed when felled by municipal civil protection. -/
def autorizacaoArt14Dispensada (a : Abate) : Bool :=
  lei59Afastada a || (a.especialProtecao && a.porProtecaoCivilMunicipal)

/-- Source: Lei 9-C/2026 [corpo] art. 6 n.º 3 (vigor 1900-01-01). Inventory update deadline after n.º 2 fellings. -/
def prazoInventario : Date := ⟨2026, 12, 31⟩

/-- Source: Lei 9-C/2026 [corpo] art. 6 n.º 3 (vigor 1900-01-01). Municipality complies (inventory updated and sent
to the ICNF by the deadline) — only owed if there were fellings under n.º 2. -/
def inventarioCumprido (houveAbateN2 : Bool) (remetido : Option Date) : Bool :=
  !houveAbateN2 || match remetido with
    | some d => decide (d ≤ prazoInventario)
    | none => false

theorem art6_n2_condition_moot_under_n1 (a : Abate) (h : lei59Afastada a = true) :
    autorizacaoArt14Dispensada a = true := by
  simp [autorizacaoArt14Dispensada, h]

/-! ## Article 7 — utilização do domínio público -/

structure Ocupacao where
  /-- temporary occupation of State / municipal public domain for reconstruction in the covered concelhos -/
  temporariaReconstrucao : Bool
  hidrico : Bool
  /-- domínio público militar, or special protection zone of prisons / youth-custody centres -/
  zonaExcluida : Bool

inductive ControloOcupacao | tituloUtilizacaoPrivativa | comunicacaoPrevia (dias : Nat) | nenhum
  deriving DecidableEq, Repr

/-- Source: Lei 9-C/2026 [corpo] art. 7 n.ºs 1-3 (vigor 1900-01-01). Control on the occupation, read literally:
n.º 3 excludes the listed zones from n.º 2 only. -/
def controloOcupacao (o : Ocupacao) : ControloOcupacao :=
  if !o.temporariaReconstrucao then .tituloUtilizacaoPrivativa
  else if o.hidrico && !o.zonaExcluida then .comunicacaoPrevia 10
  else .nenhum

/-- Source: Lei 9-C/2026 [corpo] art. 7 n.º 1 (vigor 1900-01-01). The occupation must last strictly the minimum
period needed for the works. -/
def ocupacaoLicita (o : Ocupacao) (apenasPeriodoMinimo : Bool) : Bool :=
  !o.temporariaReconstrucao || apenasPeriodoMinimo

/-- Source: Lei 9-C/2026 [corpo] art. 7 n.º 2 (vigor 1900-01-01). Hydric private use may start 10 days after
submission. -/
def usoHidricoPodeIniciar (submissao inicio : Date) : Bool := elapsed submissao inicio 10

/-- Finding that depends on the reading: if art. 7 n.º 3 only sets n.º 2 aside, a military zone in
the hydric domain has no control, while the ordinary hydric domain needs a prior communication. No
defect if those zones go back to the general regime, with a title. -/
theorem excluded_zone_less_control :
    controloOcupacao ⟨true, true, true⟩ = .nenhum ∧
    controloOcupacao ⟨true, true, false⟩ = .comunicacaoPrevia 10 := by decide

/-- Under that same reading, the military domain outside the hydric one needs no title either. -/
theorem military_dry_land_no_title : controloOcupacao ⟨true, false, true⟩ = .nenhum := by decide

/-! ## Article 9 — molduras contraordenacionais -/

structure Moldura where
  min : Cents
  max : Cents

/-- Source: Lei 9-C/2026 [corpo] art. 9 (vigor 1900-01-01). Both limits raised by 25 % for contraordenações in
reconstruction / support procedures; result in hundredths of a cent (exact). -/
def molduraAgravada (noAmbito : Bool) (m : Moldura) : Moldura :=
  if noAmbito then ⟨m.min * 125, m.max * 125⟩ else ⟨m.min * 100, m.max * 100⟩

theorem molduraAgravada_ordered (b : Bool) (m : Moldura) (h : m.min ≤ m.max) :
    (molduraAgravada b m).min ≤ (molduraAgravada b m).max := by
  unfold Cents at *; cases b <;> simp [molduraAgravada] <;> omega

/-- The rule has no temporal condition: it reaches facts in the retroactive window of art. 20 n.º 1. -/
theorem art9_window_nonempty (m : Moldura) (h : 0 < m.min) :
    (molduraAgravada true m).min > (molduraAgravada false m).min := by
  unfold Cents at *; simp [molduraAgravada]; omega

/-! ## Article 11 — produto das coimas -/

/-- Source: Lei 9-C/2026 [corpo] art. 11 a) (vigor 1900-01-01). State share (60 %), hundredths of a cent. -/
def parteEstado (coima : Cents) : Int := coima * 60
/-- Source: Lei 9-C/2026 [corpo] art. 11 b) (vigor 1900-01-01). Inspecting entity share (40 %), hundredths of a cent. -/
def parteFiscalizadora (coima : Cents) : Int := coima * 40

theorem split_exhaustive (c : Cents) : parteEstado c + parteFiscalizadora c = c * 100 := by
  unfold Cents at *; simp [parteEstado, parteFiscalizadora]; omega

/-! ## Article 13 — agravamento das molduras penais -/

inductive CrimeCP | art256 | art257 | art348A | outro
  deriving DecidableEq, Repr

structure Facto where
  crime : CrimeCP
  data : Date
  /-- DL 40-A/2026 in force on that date (input: its vigência was not read) -/
  vigenciaDL40A : Bool
  conexaoDireta : Bool
  dirigenteComPoderDecisorio : Bool

/-- Source: Lei 9-C/2026 [corpo] art. 13 n.º 1 (vigor 1900-01-01). Conditions of the special aggravation. -/
def agravamentoAplica (f : Facto) : Bool :=
  f.crime != .outro && f.vigenciaDL40A && emVigor f.data && f.conexaoDireta

/-- Source: Lei 9-C/2026 [corpo] art. 13 n.ºs 1, 2 (vigor 1900-01-01). A penalty limit (min or max) after
aggravation, in sixths of the base unit: +1/3 (×8/6), or +1/2 (×9/6) for a dirigente. -/
def limiteAgravadoSextos (f : Facto) (limite : Nat) : Nat :=
  if agravamentoAplica f then (if f.dirigenteComPoderDecisorio then limite * 9 else limite * 8)
  else limite * 6

theorem art13_never_before_entry (f : Facto) (limite : Nat) (h : f.data < entradaEmVigor) :
    limiteAgravadoSextos f limite = limite * 6 := by
  have : ¬ entradaEmVigor ≤ f.data := by simp only [date_le_iff, date_lt_iff, Date.key, entradaEmVigor] at *; omega
  simp [limiteAgravadoSextos, agravamentoAplica, emVigor, this]

theorem dirigente_heavier (f : Facto) (l : Nat) (hl : 0 < l) (h : agravamentoAplica f = true) :
    limiteAgravadoSextos { f with dirigenteComPoderDecisorio := false } l <
    limiteAgravadoSextos { f with dirigenteComPoderDecisorio := true } l := by
  have h' : ∀ b, agravamentoAplica { f with dirigenteComPoderDecisorio := b } = true := fun _ => h
  simp [limiteAgravadoSextos, h']; omega

/-! ## Article 15 — operações de gestão florestal -/

/-- Source: Lei 9-C/2026 [corpo] art. 15 n.º 3 (vigor 1900-01-01). Owner communication deadline. -/
def prazoComunicacaoProprietario : Date := ⟨2026, 3, 25⟩
/-- Source: Lei 9-C/2026 [corpo] art. 15 n.º 3 (vigor 1900-01-01). Autarquia transmits to the ICNF by this date. -/
def prazoTransmissaoAutarquia : Date := ⟨2026, 3, 31⟩
/-- Source: Lei 9-C/2026 [corpo] art. 15 n.º 5 (vigor 1900-01-01). From this date ICNF authorization is required. -/
def inicioAutorizacaoICNF : Date := ⟨2026, 4, 1⟩
/-- Source: Lei 9-C/2026 [corpo] art. 15 n.º 1 (vigor 1900-01-01). Operations start by this date. -/
def prazoInicioOperacoes : Date := ⟨2026, 6, 1⟩

/-- Source: Lei 9-C/2026 [corpo] art. 15 n.º 1 (vigor 1900-01-01). Forest spaces subject to the operations. -/
def sujeitoGestaoFlorestal (predioRusticoPrivado noConcelhoCalamidade materialAfetadoRiscoSignificativo : Bool) :
    Bool := predioRusticoPrivado && noConcelhoCalamidade && materialAfetadoRiscoSignificativo

inductive Posicao | executaPorSuaConta | opoe | semManifestacao
  deriving DecidableEq, Repr

structure Comunicacao where
  data : Date
  pretendeExecutar : Bool
  /-- proof of ownership or a sworn declaration -/
  provaPropriedade : Bool

/-- Source: Lei 9-C/2026 [corpo] art. 15 n.º 3 (vigor 1900-01-01). Owner position resulting from the communication
(late or unproven communications count as no valid manifestation of intent). -/
def posicao : Option Comunicacao → Posicao
  | some c =>
    if decide (c.data ≤ prazoComunicacaoProprietario) && c.provaPropriedade then
      (if c.pretendeExecutar then .executaPorSuaConta else .opoe)
    else .semManifestacao
  | none => .semManifestacao

/-- Source: Lei 9-C/2026 [corpo] art. 15 n.º 3 (vigor 1900-01-01). Autarquia transmitted in time. -/
def transmissaoAtempada (transmitida : Date) : Bool := decide (transmitida ≤ prazoTransmissaoAutarquia)

/-- Source: Lei 9-C/2026 [corpo] art. 15 n.º 1 (vigor 1900-01-01). Operations started in time. -/
def inicioAtempado (inicio : Date) : Bool := decide (inicio ≤ prazoInicioOperacoes)

/-- Source: Lei 9-C/2026 [corpo] art. 15 n.º 5 (vigor 1900-01-01). Any operation on that land needs prior ICNF
authorization. -/
def precisaAutorizacaoICNF (p : Posicao) (d : Date) : Bool :=
  decide (inicioAutorizacaoICNF ≤ d) && p != .executaPorSuaConta

/-- Source: Lei 9-C/2026 [corpo] art. 15 n.º 5 (vigor 1900-01-01). Authorized: express decision or tacit approval
after 15 days. -/
def autorizado (deferimentoExpresso indeferido : Bool) (pedido d : Date) : Bool :=
  deferimentoExpresso || (!indeferido && elapsed pedido d 15)

/-- Owners had 12 days after entry into force to communicate. -/
theorem owner_window_days :
    entradaEmVigor.toDays + 12 = prazoComunicacaoProprietario.toDays := by decide

theorem late_communication_ignored (c : Comunicacao) (h : prazoComunicacaoProprietario < c.data) :
    posicao (some c) = .semManifestacao := by
  have : ¬ c.data ≤ prazoComunicacaoProprietario := by simp only [date_le_iff, date_lt_iff, Date.key, prazoComunicacaoProprietario] at *; omega
  simp [posicao, this]

/-! ## Article 16 — procedimento -/

/-- Source: Lei 9-C/2026 [corpo] art. 16 n.º 1 (vigor 1900-01-01). ICNF or the OIGP may carry out the operations. -/
def icnfHabilitado (p : Posicao) : Bool := p != .executaPorSuaConta

/-- Source: Lei 9-C/2026 [corpo] art. 16 n.º 2 a), c) (vigor 1900-01-01). Complaints are handed over once the
15-day public posting at the junta de freguesia has ended. -/
def podeEntregarReclamacoes (afixacao d : Date) : Bool := elapsed afixacao d 15

/-- Source: Lei 9-C/2026 [corpo] art. 16 n.º 2 (vigor 1900-01-01). Formalities of the contract procedure. -/
def formalidadesCumpridas (plantaAfixada avisoAfixado publicadoJornalLocal reclamacoesEntregues : Bool) : Bool :=
  plantaAfixada && avisoAfixado && publicadoJornalLocal && reclamacoesEntregues

/-- Source: Lei 9-C/2026 [corpo] art. 16 n.º 3 (vigor 1900-01-01). Parcel stays in the concurso unless the owner
opposed within the period set in the programme. -/
def parcelaNoConcurso (oposicaoNoPrazoDoPrograma : Bool) : Bool := !oposicaoNoPrazoDoPrograma

inductive ProcedimentoCCP | concursoArts155a161 | ajusteDiretoArts112a127
  deriving DecidableEq, Repr

/-- Source: Lei 9-C/2026 [corpo] art. 16 n.ºs 4, 5 (vigor 1900-01-01). Procedures available to the awarding entity. -/
def procedimentoAdmissivel (urgenciaAbsolutamenteInadiavel : Bool) : ProcedimentoCCP → Bool
  | .concursoArts155a161 => true
  | .ajusteDiretoArts112a127 => urgenciaAbsolutamenteInadiavel

/-- Finding that depends on the reading: if art. 16 n.º 3 is open to the owners of n.º 1, an owner's
opposition both empowers ICNF and takes the parcel out of the concurso. If the two oppositions are
different things, there is no defect. -/
theorem opposing_owner_excluded_from_concurso :
    icnfHabilitado (posicao (some ⟨⟨2026, 3, 20⟩, false, true⟩)) = true ∧ parcelaNoConcurso true = false := by
  decide

/-! ## Article 17 — execução dos contratos -/

/-- Source: Lei 9-C/2026 [corpo] art. 17 n.º 1 (vigor 2026-06-27). Last day (day number) to report missing
timber: two working days after the start of execution. -/
def prazoInformarDesaparecimento (C : Cal) (inicioExecucao : Nat) : Nat := addC C.biz inicioExecucao 2

/-- Source: Lei 9-C/2026 [corpo] art. 17 n.º 1 (vigor 2026-06-27). Pro-rata compensation, exact as a pair
(numerator, denominator): value × missing / existing; no compensation if not reported in time. -/
def compensacao (C : Cal) (inicioExecucao dataInformacao : Nat) (comprovado : Bool)
    (valor : Cents) (existente desaparecido : Nat) : Int × Nat :=
  if comprovado && decide (dataInformacao ≤ prazoInformarDesaparecimento C inicioExecucao)
  then (valor * desaparecido, existente) else (0, 1)

/-- Source: Lei 9-C/2026 [corpo] art. 17 n.º 4 (vigor 2026-06-27). Claim by an unidentified owner within five
years (start not stated: parameter); the amount carries no interest. -/
def reclamacaoTempestiva (inicioPrazo d : Date) : Bool :=
  decide (d < (⟨inicioPrazo.y + 5, inicioPrazo.m, inicioPrazo.d⟩ : Date))

/-- Source: Lei 9-C/2026 [corpo] art. 17 n.º 4 (vigor 2026-06-27). Amount paid on a timely claim: exactly the
amount due, without interest. -/
def montanteReclamado (devido : Cents) (inicioPrazo d : Date) : Cents :=
  if reclamacaoTempestiva inicioPrazo d then devido else 0

/-- Source: Lei 9-C/2026 [corpo] art. 17 n.º 6 (vigor 2026-06-27). Priority: operations on timber endangering
people and property come first. -/
def prioridade (perigoPessoasBens : Bool) : Nat := if perigoPessoasBens then 0 else 1

/-- Any five-year period starting while the law is in force ends after its cessation. -/
theorem claim_outlasts_vigencia (s : Date) (hs : emVigor s = true) :
    fimVigencia < (⟨s.y + 5, s.m, s.d⟩ : Date) := by
  simp only [emVigor, fimVigencia, entradaEmVigor, date_le_iff, date_lt_iff, Date.key, Bool.and_eq_true, decide_eq_true_eq] at *
  omega

theorem report_after_start (C : Cal) (s : Nat) : s + 2 ≤ prazoInformarDesaparecimento C s :=
  addC_ge _ _ _

/-! ## Articles 17-B, 17-C, 17-E — ETAM -/

structure ConteudoComunicacaoETAM where
  identificacaoRequerente : Bool
  localizacaoGeorreferenciada : Bool
  areaEstimada : Bool
  especiesMadeira : Bool
  prazoFuncionamento : Bool
  declaracaoSegurancaFitossanitaria : Bool
  responsavelGestao : Bool
  descricaoRequisitosSeguranca : Bool

/-- Source: Lei 9-C/2026 [corpo] art. 17-B n.º 3 (vigor 2026-06-27). All eight items a)-h) must appear. -/
def comunicacaoCompleta (c : ConteudoComunicacaoETAM) : Bool :=
  c.identificacaoRequerente && c.localizacaoGeorreferenciada && c.areaEstimada && c.especiesMadeira &&
    c.prazoFuncionamento && c.declaracaoSegurancaFitossanitaria && c.responsavelGestao &&
    c.descricaoRequisitosSeguranca

/-- Source: Lei 9-C/2026 [corpo] art. 17-B n.º 4 (vigor 2026-06-27). A complete comunicação dispenses any other
licence, authorization or opinion (subject to art. 17-D, an input). -/
def licencasDispensadas (c : ConteudoComunicacaoETAM) (ressalva17D : Bool) : Bool :=
  comunicacaoCompleta c && !ressalva17D

inductive PerigoIncendio | reduzido | moderado | elevado | muitoElevado | maximo
  deriving DecidableEq, Repr

/-- Source: Lei 9-C/2026 [corpo] art. 17-C n.º 2 (vigor 2026-06-27). First-intervention means required while
works take place at fire danger «muito elevado» or «máximo». -/
def meiosPrimeiraIntervencaoExigidos (trabalhosEmCurso : Bool) (p : PerigoIncendio) : Bool :=
  trabalhosEmCurso && (p == .muitoElevado || p == .maximo)

/-- Source: Lei 9-C/2026 [corpo] art. 17-C n.ºs 1, 4 (vigor 2026-06-27). Breach of the loading-site safety
distances (DL 82/2021 art. 47, an input) is the contraordenação of DL 82/2021 art. 72 n.º 1 d). -/
def contraordenacaoEquiparada (cumpreDistanciasMinimas : Bool) : Bool := !cumpreDistanciasMinimas

/-- Source: Lei 9-C/2026 [corpo] art. 17-E n.º 1 (vigor 2026-06-27). Closure duties met. -/
def encerramentoCumprido (materialRemovido estruturasRetiradas : Bool) : Bool :=
  materialRemovido && estruturasRetiradas

/-- Source: Lei 9-C/2026 [corpo] art. 17-E n.º 2 (vigor 2026-06-27). Closure notified to the câmara and ICNF at
least five days in advance. -/
def avisoEncerramentoAtempado (aviso encerramento : Date) : Bool := elapsed aviso encerramento 5

end Law.Acts.Lei_9_C_2026.P007
