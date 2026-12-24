import Law.Common
import Law.Prazos.Counting
import Law.Financeiro.CVM

/-!
# Código dos Valores Mobiliários: public offers, takeover bids, trading venues, admission

## Articles formalized (DL 486/1999, annex)
* Offers in general: 109 (scope, 12 000 000 € over 12 months), 110-A (optional qualification), 118
  (decision on registration, tacit refusal, extinction), 126 and 133 n.º 3 (withdrawing an acceptance),
  128-A (revision), 133 (suspension), 153 (end of the right to damages), 163 (failed admission).
* Takeover bids: 175, 176-A, 176-B, 182, 182-A, 183, 185, 185-A, 186, 189.
* Venues and admission: 200-A, 201-A, 209, 218, 224, 227.

## Modelling choices and readings
* Days are day numbers (`Date.toDays`); periods in months start from a `Date`. The calendar `C` of
  holidays and closures is a parameter (`Law.Prazos.Cal`).
* Periods for a decision or an opposition of the CMVM (118 n.º 1, 218 n.º 3) are counted under CPA
  art. 87.º (working days). Periods for private parties follow CC art. 279.º (`ccEnd`: continuous,
  "oito dias" is one week, an end on a Sunday or holiday moves on). "Dias úteis" is `C.biz`.
* Periods in months or years (118 n.º 5 and 6, 153, 182-A n.º 7, 224 n.º 3) follow CC art. 279.º c)
  and e) (`fimMeses`), also when the CMVM is the subject. Two readings:
  - Chosen: these periods follow CC art. 279.º, with no suspension on Saturdays, Sundays and
    holidays; an end on a Saturday is not moved (CC 279.º e) moves only an end on a Sunday or
    holiday, unlike CPA art. 87.º f)).
  - Alternative: CPA art. 87.º c) ("O prazo fixado suspende-se nos sábados, domingos e feriados"),
    which d) lifts only for periods "fixados em mais de seis meses". It would reach the 3 and 6
    months of art. 118.º n.ºs 5 a) and 6 and the month of art. 224.º n.º 3, when the CMVM is the
    subject.
  `limite118` does not suspend the period, unlike `fimDecisao118` (art. 364.º-A n.º 2).
  The two years of art. 153 are an outer limit ("cessa, em qualquer caso"), like a prescription, and
  do not move off a Sunday or holiday; the other reading moves them, as the three years of art. 79
  n.º 3 move (batch 002), because they limit an action. The six months are for an act in court, so
  their end passes from a Sunday, a holiday or the judicial holidays (CC art. 279.º e)). The other
  reading: the right may be exercised out of court, and then the judicial holidays do not count.
  Art. 238 n.º 3 b) is read alike (batch 004).
* Art. 109 n.º 4: the 12 months are the rolling window ending on the day of the offer
  (`agregado12m`).
* Periods counted backwards ("até dois dias antes do fim") are plain subtraction, without transfer;
  "até ao final do quinto dia útil anterior ao termo" holds for a day `d` when at least five
  working days fall between `d` (included) and the last day (excluded): `uteisAntes`.
* "Imediatamente", "devidamente justificadas", "modo relevante", "interesses dos destinatários" and
  the like are named `Bool` inputs.
* Art. 126 n.º 2, "em prazo inferior": the offer documents may bring the cut-off nearer to the end of the
  offer (fewer than five days before it), not further from it.
* Art. 118 n.º 5: the extinction stops being possible once the CMVM has decided on the registration.
* Art. 185-A n.º 4: the ban has no written end; it is read as lasting until the result of the
  registered offer, when n.º 1 b) opens the way again.
* Art. 185-A n.º 5: the four days replace every period now listed in art. 181.º n.º 1, and the eight days
  replace art. 175.º n.º 2 b) as a whole, so also the extension for exchange offers.
* Art. 182 n.º 2 c): a contrario, acts executing an earlier decision already partly executed are outside
  the limitation.
* Art. 227 n.º 6: read as a condition: shares are admitted only after definitive registration.
* A window of some months before a date is counted back from that date (`Law.Prazos.mesesAntes`): it
  starts on the corresponding day, or at the end of a shorter month.

## Findings
* `resolucao163_divergencia`: art. 163.º n.º 1 a) gives the right to withdraw when admission was not
  requested by the time the result is determined; n.º 2 ties the communication to no request having been
  made "nesse prazo". Depends on the reading: if "nesse prazo" is the 60 days just mentioned, a late
  request takes away the right that n.º 1 gave; if it is the period of n.º 1 a), it does not.
* `dever187_proibido_por_186`: a bidder who passes one third through a partial offer must
  immediately bid for everything (187.º n.º 1) and may not launch any bid for 12 months (186.º).
  Art. 186.º has no exception for mandatory bids ("qualquer oferta pública de aquisição"; art. 185-A
  n.ºs 1 and 4 say "voluntária" where they mean it). Three things remove the conflict: the CMVM
  authorization of 186.º; proof before the CMVM of no dominant influence (187.º n.º 2); and the
  suspension of the duty for 120 days (190.º n.º 1; n.º 5 restores it if the sale fails). The
  theorem fixes `semInfluencia = false`, so the proof of 187.º n.º 2 is not modelled, and it has
  no 190.º suspension.
  Depends on the reading: if 187.º prevails as the special rule, 186.º does not reach it.
* `suspensao133_remissao_morta`: art. 133.º n.º 2 depends on "as circunstâncias referidas no artigo
  142.º", which is revoked (Lei 99-A/2021, from 2022-01-01); read literally the bidder's duty to
  suspend never arises. No later amendment of the CVM in the DB (Lei 1/2025, DL 171/2026) touches
  133.º. For takeover bids 176.º-B n.º 1 now has the circumstances (128.º is another matter).
* `registo110A_sem_efeito`: every provision for whose purposes art. 110.º-A grants the status of
  qualified investor is revoked, as is the one that had the criteria for small companies. The
  status serves only the three references in 110.º-A n.º 1 (109.º n.º 3 c), 112.º n.º 3 and
  134.º n.º 2), all revoked. Art. 321.º-A n.º 1 still speaks of "investidores não qualificados"
  ("Os contratos de intermediação financeira celebrados com investidores não qualificados devem,
  pelo menos, conter:"), but that is not a use of the status. Lei 35/2018 art. 28 reads the
  "investidores qualificados, na aceção do Código dos Valores Mobiliários" of other acts (CSC 341.º,
  342.º, 349.º) as professional investors.

## Observations (not claimed as errors)
* `registo_tardio_obriga_a_prorrogar`, `registo_tardio_excede_dez_semanas`: a competing bid registered less
  than two weeks before the end of the first forces an extension of the first; if the first already
  had ten weeks, it goes beyond the maximum of 183.º n.º 1 (183.º n.º 2 allows extensions, with no limit).
* `quorum_regressa_ao_teto`: when the 18 months of art. 182.º-A n.º 7 end, the 75 % ceiling of n.º 2 is back.

## Left out
* 110-A n.ºs 3–4, 118 n.ºs 8, 11, 12, 201-A n.ºs 3, 5, 9, 209 n.ºs 7–9 (the DB prints two versions
  of n.º 8; DL 171/2026 art. 2 gives the one with "ou utilizadores"), 224 n.ºs 4–5, 227 n.ºs
  2 and 7: descriptions, powers and references to EU law.
* Revoked paragraphs: 109 n.ºs 2–3, 118 n.ºs 2, 9, 10, 185 n.ºs 4–6, 201-A n.º 4, 209 n.ºs 4–5.
* 126 n.º 1 (form), 182-A n.º 6 and 189 n.º 3 (disclosure duties without a period), 200-A
  n.ºs 2, 3, 7 and 9 c) (references, internal mechanisms, criteria for judging liquidity).
-/

namespace Law.Acts.DL_486_1999.P003
open Law Law.Date Law.Prazos
open Law.Financeiro.CVM (Exceeds minPrice)

/-! ## Common pieces -/

/-- Last day of a period of `k` months from `t` (CC art. 279.º c) and e)). -/
def fimMeses (C : Cal) (t : Date) (k : Nat) : Nat := roll (ccOpen C) (toDays (addMonths t k))

/-- Working days from `d` (included) to `e` (excluded). -/
def uteisAntes (C : Cal) (d e : Nat) : Nat :=
  ((List.range (e - d)).filter fun i => C.biz (d + i)).length

/-- `d` is not later than the end of the `k`-th working day before `e` (`k ≥ 1`). -/
def ateUtilAnterior (C : Cal) (k d e : Nat) : Prop := k ≤ uteisAntes C d e

instance (C : Cal) (k d e : Nat) : Decidable (ateUtilAnterior C k d e) :=
  inferInstanceAs (Decidable (k ≤ _))

/-! ## Art. 109.º: public offers and the small-offer exclusion -/

/-- What is being offered. -/
structure TipoOferta where
  /-- offer of securities to the public -/
  aoPublico : Bool
  /-- EU law requires prior disclosure of a prospectus or of another document -/
  exigeProspetoOuDocumento : Bool
  /-- takeover bid within art. 173.º -/
  aquisicao173 : Bool

/-- Source: DL 486/1999 [anexo] art. 109 n.º 1 (vigor 2026-09-01). Which offers are public. -/
def ofertaPublica (o : TipoOferta) : Bool :=
  (o.aoPublico && o.exigeProspetoOuDocumento) || o.aquisicao173

/-- An offer by one issuer or offeror: its date and the total value offered in the European Union. -/
structure OfertaValor where
  data : Date
  valorUE : Cents

/-- Value offered in the 12 months ending on day `d` (`d` included). -/
def agregado12m (os : List OfertaValor) (d : Date) : Cents :=
  ((os.filter fun o => o.data.toDays ≤ d.toDays && d.toDays < (addMonths o.data 12).toDays).map
    (·.valorUE)).foldr (· + ·) (0 : Int)

/-- Source: DL 486/1999 [anexo] art. 109 n.º 4 (vigor 2026-09-01). The title does not apply to an offer
of securities to the public when the total of the same issuer or offeror over 12 months is under
12 000 000 €. `os` includes the offer made on day `d`; exemptions of EU law are separate. -/
def foraDoTitulo (t : TipoOferta) (os : List OfertaValor) (d : Date) : Bool :=
  t.aoPublico && decide (agregado12m os d < (1200000000 : Int))

/-- A further offer never brings back an exclusion already lost. -/
theorem outra_oferta_nao_exclui (t : TipoOferta) (os : List OfertaValor) (o : OfertaValor) (d : Date)
    (hv : (0 : Int) ≤ o.valorUE) (h : foraDoTitulo t (o :: os) d = true) :
    foraDoTitulo t os d = true := by
  simp only [foraDoTitulo, Bool.and_eq_true, decide_eq_true_eq] at *
  refine ⟨h.1, ?_⟩
  have h2 := h.2
  unfold agregado12m at *
  rw [List.filter_cons] at h2
  split at h2
  · simp only [List.map_cons, List.foldr_cons] at h2
    simp only [Cents] at *
    omega
  · exact h2

/-! ## Art. 110.º-A: optional qualification -/

/-- A natural person asking for the status. -/
structure Singular where
  residenteEmPortugal : Bool
  /-- transactions of significant size in each of the last four quarters -/
  operacoes : Fin 4 → Nat
  carteira : Cents
  /-- at least one year, now or in the past, in the financial sector in a position that requires
  knowledge of investment in securities -/
  umAnoNoSetor : Bool

/-- Number of the three requirements of al. b) that are met. The average of 10 transactions per quarter
over four quarters is a total of 40. -/
def requisitosSingular (p : Singular) : Nat :=
  (if 40 ≤ p.operacoes 0 + p.operacoes 1 + p.operacoes 2 + p.operacoes 3 then 1 else 0) +
  (if (50000000 : Int) < p.carteira then 1 else 0) +
  (if p.umAnoNoSetor then 1 else 0)

/-- Who applies: a small or medium-sized company (with the number of criteria of art. 30.º n.º 2 b) met by
its latest accounts) or a natural person. -/
inductive Candidato where
  | pme (sedeEstatutariaEmPortugal : Bool) (criteriosDoArt30 : Nat)
  | singular (p : Singular)

/-- Source: DL 486/1999 [anexo] art. 110-A n.º 1 (vigor 1900-01-01). Who may be treated as a qualified
investor: an SME meeting only one of the criteria, or a person meeting two of three requirements, and
only if entered in the CMVM register. -/
def qualificado110A (inscrito : Bool) : Candidato → Bool
  | .pme sede n => inscrito && sede && n == 1
  | .singular p => inscrito && p.residenteEmPortugal && decide (2 ≤ requisitosSingular p)

/-- Source: DL 486/1999 [anexo] art. 110-A n.º 2 (vigor 1900-01-01). A registered entity must report a change
that affects its qualification. -/
def deveComunicarAlteracao (antes depois : Candidato) : Bool :=
  qualificado110A true antes && !qualificado110A true depois

/-- Provisions to which art. 110.º-A n.º 1 refers. -/
inductive Remissao110A where
  | art109n3c | art112n3 | art134n2 | art30n2b
  deriving DecidableEq

/-- Whether the provision is in force in the consolidated text: 109.º n.º 3, 112.º n.º 3 and 30.º n.º 2
are marked as revoked there, and art. 134.º is revoked as a whole. -/
def Remissao110A.emVigor : Remissao110A → Bool
  | .art109n3c | .art112n3 | .art134n2 | .art30n2b => false

/-- Source: DL 486/1999 [anexo] art. 110-A n.º 1 (vigor 1900-01-01). The status counts only "para efeitos do
disposto" in three provisions, so it has effect for `fim` only if `fim` is one of them and in force. -/
def efeito110A (inscrito : Bool) (c : Candidato) (fim : Remissao110A) : Bool :=
  qualificado110A inscrito c && fim != .art30n2b && fim.emVigor

/-- FINDING. Registration under art. 110.º-A has no effect for any applicant and any purpose named in it. -/
theorem registo110A_sem_efeito (i : Bool) (c : Candidato) (fim : Remissao110A) :
    efeito110A i c fim = false := by
  cases fim <;> simp [efeito110A, Remissao110A.emVigor]

/-! ## Art. 118.º: decision on the registration of a takeover bid -/

/-- Source: DL 486/1999 [anexo] art. 118 n.ºs 1 e 3 (vigor 2022-01-01). Last day for the CMVM to communicate the
registration, its refusal or the need for further information: eight days from the application.
`suspenso` marks the days on which the period is suspended (art. 364.º-A n.º 2). -/
def fimDecisao118 (C : Cal) (suspenso : Nat → Bool) (pedido : Nat) : Nat :=
  roll C.opn (addC (fun d => C.biz d && !suspenso d) pedido 8)

/-- What the CMVM communicated. -/
inductive Comunicacao118 where
  | registo
  | recusa
  /-- further information needed, with reasons -/
  | informacoes
  deriving DecidableEq

/-- State of the application. -/
inductive Estado118 where
  | pendente | registada | recusada | informacoesPedidas | indeferimentoTacito
  deriving DecidableEq

/-- Source: DL 486/1999 [anexo] art. 118 n.ºs 1, 3 e 4 (vigor 2022-01-01). State on day `d`: a communication in
time counts; without one the application is tacitly refused when the period ends. -/
def estado118 (C : Cal) (suspenso : Nat → Bool) (pedido : Nat) (com : Option (Nat × Comunicacao118))
    (d : Nat) : Estado118 :=
  let fim := fimDecisao118 C suspenso pedido
  let semDecisao := if d ≤ fim then Estado118.pendente else .indeferimentoTacito
  match com with
  | none => semDecisao
  | some (c, t) =>
      if c ≤ d ∧ c ≤ fim then
        match t with
        | .registo => .registada
        | .recusa => .recusada
        | .informacoes => .informacoesPedidas
      else semDecisao

/-- Source: DL 486/1999 [anexo] art. 118 n.º 7 (vigor 2022-01-01). Registration implies approval of the
prospectus. -/
def prospetoAprovado (e : Estado118) : Bool := e == .registada

/-- Counting only a part of the days never ends earlier; so silence cannot be read as a refusal before
the tenth calendar day after the application, for any calendar and any suspension. -/
theorem silencio_so_apos_dez_dias (C : Cal) (susp : Nat → Bool) (s d : Nat) (h : d ≤ s + 10) :
    estado118 C susp s none d = .pendente := by
  have h1 := cpa_weekend_floor C s 8 (by omega)
  have h2 : addC C.biz s 8 ≤ addC (fun d => C.biz d && !susp d) s 8 :=
    addC_sub _ _ (by intro z hz; simp at hz; exact hz.1) s 8
  have h3 := roll_mono C.opn h2
  have h4 : s + 10 ≤ fimDecisao118 C susp s := by
    unfold fimDecisao118
    simp only [cpaEnd] at h1
    simp at h1
    omega
  simp only [estado118]
  rw [if_pos (by omega)]

/-- A bidder's launch conditions. -/
structure Condicoes118 where
  /-- the bidder made the launch subject to conditions -/
  haCondicoes : Bool
  /-- a condition concerns a preliminary question (CPA art. 38.º) -/
  questaoPrejudicial : Bool
  /-- day on which the first condition became impossible or failed -/
  falhou : Option Nat
  /-- new last day set by the CMVM, for duly justified reasons of the bidder's legitimate interest, taking the
  market, the target and investors into account; with several extensions, the last one -/
  prorrogadoAte : Option Nat
  /-- day on which the CMVM decided on the registration -/
  decidido : Option Nat

/-- Source: DL 486/1999 [anexo] art. 118 n.ºs 5 a) e 6 (vigor 2022-01-01). Day on which the conditional procedure
lapses by time: three months from the application, six for a preliminary question, or the extended
day. No suspension of the period is modelled (see the readings in the header). -/
def limite118 (C : Cal) (pedido : Date) (c : Condicoes118) : Nat :=
  let base := fimMeses C pedido (if c.questaoPrejudicial then 6 else 3)
  match c.prorrogadoAte with
  | some p => max base p
  | none => base

/-- Source: DL 486/1999 [anexo] art. 118 n.º 5 a) e b) e n.º 6 (vigor 2022-01-01). Day on which the registration
procedure is extinguished, if it is: at the time limit or when a launch condition fails, whichever is
first, unless the CMVM had decided before. -/
def extincao118 (C : Cal) (pedido : Date) (c : Condicoes118) : Option Nat :=
  if c.haCondicoes then
    let x := match c.falhou with
      | some f => min f (limite118 C pedido c)
      | none => limite118 C pedido c
    match c.decidido with
    | some r => if r ≤ x then none else some x
    | none => some x
  else none

/-- Source: DL 486/1999 [anexo] art. 118 n.º 5 c) (vigor 2022-01-01). The CMVM must immediately disclose an
extinction caused by a failed condition ("alínea anterior"), and only that one. -/
def cmvmDivulgaExtincao (C : Cal) (pedido : Date) (c : Condicoes118) : Bool :=
  match c.falhou, extincao118 C pedido c with
  | some f, some x => f == x
  | _, _ => false

/-! ## Arts. 126.º, 128.º-A and 133.º -/

/-- Source: DL 486/1999 [anexo] art. 126 n.º 2 (vigor 1900-01-01). An acceptance may be withdrawn, by notice to the
intermediary that received it, until five days before the end of the offer, or nearer to the end if
the offer documents say so. `docs` is the number of days in the documents, if any. -/
def podeRevogar126 (fimOferta : Nat) (docs : Option Nat) (d : Nat) : Prop :=
  d + min 5 (docs.getD 5) ≤ fimOferta

/-- Source: DL 486/1999 [anexo] art. 128-A (vigor 2022-01-01). The bidder may revise the terms until two days before
the end, with CMVM authorization, if the offer does not become globally less favourable. -/
def podeRever (fimOferta d : Nat) (autorizadaCMVM globalmenteMenosFavoravel : Bool) : Prop :=
  d + 2 ≤ fimOferta ∧ autorizadaCMVM = true ∧ globalmenteMenosFavoravel = false

/-- Source: DL 486/1999 [anexo] art. 133 n.º 1 (vigor 1900-01-01). The CMVM must suspend the offer for an illegality or
breach of regulation that can be cured. -/
def cmvmDeveSuspender (ilegalidadeOuViolacao sanavel : Bool) : Bool := ilegalidadeOuViolacao && sanavel

/-- How the reference of art. 133.º n.º 2 to art. 142.º is read. -/
inductive Leitura133 where
  /-- to art. 142.º as a provision in force -/
  | literal
  /-- to the circumstances it described (a relevant deficiency, new fact or fact not considered, between
  approval of the prospectus and the end of the offer), today in art. 176.º-B n.º 1 for takeover bids -/
  | circunstancias

/-- Art. 142.º is revoked in the consolidated text. -/
def art142EmVigor : Bool := false

/-- Source: DL 486/1999 [anexo] art. 133 n.º 2 (vigor 1900-01-01). The bidder must suspend the offer, until the
addendum or correction is published, when the circumstances of art. 142.º occur. -/
def oferenteDeveSuspender (l : Leitura133) (circunstancias adendaPublicada : Bool) : Bool :=
  circunstancias && !adendaPublicada && (match l with
    | .literal => art142EmVigor
    | .circunstancias => true)

/-- FINDING. On the literal reading the duty never arises; the two readings differ in every case in
which the circumstances occur and no addendum is published. -/
theorem suspensao133_remissao_morta (c a : Bool) :
    oferenteDeveSuspender .literal c a = false ∧
    (oferenteDeveSuspender .literal c a ≠ oferenteDeveSuspender .circunstancias c a ↔
      c = true ∧ a = false) := by
  cases c <;> cases a <;> decide

/-- Source: DL 486/1999 [anexo] art. 133 n.º 3 (vigor 1900-01-01). After a suspension, an acceptance may be withdrawn
until the 5th day after the suspension ends, and what was delivered is returned. -/
def podeRevogarAposSuspensao (C : Cal) (fimSuspensao d : Nat) : Prop := d ≤ ccEnd C fimSuspensao 5

/-- Source: DL 486/1999 [anexo] art. 133 n.º 4 (vigor 1900-01-01). Last day of one period of suspension: at most 10
working days. -/
def fimMaximoSuspensao (C : Cal) (inicio : Nat) : Nat := addC C.biz inicio 10

/-- Source: DL 486/1999 [anexo] art. 133 n.ºs 4 e 5 (vigor 1900-01-01). The CMVM must order the withdrawal of the offer
when the 10 working days are over and the defects were not cured by then (`sanado`: day of the cure). -/
def deveOrdenarRetirada (C : Cal) (inicio : Nat) (sanado : Option Nat) (d : Nat) : Prop :=
  fimMaximoSuspensao C inicio < d ∧ ∀ s, sanado = some s → fimMaximoSuspensao C inicio < s

/-! ## Art. 153.º: end of the right to damages -/

/-- Source: DL 486/1999 [anexo] art. 153 (vigor 2013-02-07). The right to damages for the prospectus may be
exercised until six months after knowledge of the deficiency, passed as for an act in court, and
never later than two years after the prospectus ceased to be valid, which do not move (see the
header). -/
def podeExigirIndemnizacao (C : Cal) (conhecimento fimVigencia : Date) (d : Nat) : Prop :=
  d ≤ ccEndJuizo C (addMonths conhecimento 6).toDays 0 ∧ d ≤ (addMonths fimVigencia 24).toDays

/-- Known on 2 February 2026, the six months end in the judicial holidays: the last day is 1
September. -/
example : podeExigirIndemnizacao pt ⟨2026, 2, 2⟩ ⟨2026, 1, 1⟩ (toDays ⟨2026, 9, 1⟩) ∧
    ¬ podeExigirIndemnizacao pt ⟨2026, 2, 2⟩ ⟨2026, 1, 1⟩ (toDays ⟨2026, 9, 2⟩) := by
  unfold podeExigirIndemnizacao
  decide +kernel

/-- Whoever learns of the deficiency after the two years has no period at all. -/
theorem conhecimento_tardio (C : Cal) (k v : Date) (d : Nat)
    (hk : (addMonths v 24).toDays < k.toDays) (hd : k.toDays ≤ d) :
    ¬ podeExigirIndemnizacao C k v d := by
  intro h; have := h.2; omega

/-! ## Art. 163.º: failed admission to trading -/

structure Oferta163 where
  /-- the offer stated that the securities were to be admitted to a regulated market -/
  anunciouAdmissao : Bool
  /-- day on which the result was determined -/
  apuramento : Nat
  /-- day on which the result was disclosed -/
  divulgacao : Nat
  /-- day on which admission was requested -/
  pedido : Option Nat
  /-- day of a refusal, and whether it rests on a fact attributable to the issuer, the offeror, the
  intermediary or a person related to them under art. 20.º n.º 1 -/
  recusa : Option (Nat × Bool)

/-- A request for admission made on or before day `d`. -/
def Oferta163.pedidoAte (o : Oferta163) (d : Nat) : Bool :=
  match o.pedido with
  | some p => decide (p ≤ d)
  | none => false

/-- Source: DL 486/1999 [anexo] art. 163 n.º 1 a) (vigor 2022-01-01). Ground: admission not requested until the
result is determined. -/
def fundamentoA (o : Oferta163) : Bool := o.anunciouAdmissao && !o.pedidoAte o.apuramento

/-- Meaning of "se nesse prazo não tiver sido apresentado pedido de admissão" (n.º 2). -/
inductive Leitura163 where
  /-- the 60 days after disclosure of the result -/
  | sessentaDias
  /-- the period of n.º 1 a), until the result is determined -/
  | ateApuramento

/-- Source: DL 486/1999 [anexo] art. 163 n.ºs 1 a) e 2 (vigor 2022-01-01). Withdrawal communicated on day `d` for lack of
a request: until 60 days after disclosure of the result, if no request was made "nesse prazo". -/
def resolveSemPedido (C : Cal) (l : Leitura163) (o : Oferta163) (d : Nat) : Bool :=
  let fim := ccEnd C o.divulgacao 60
  fundamentoA o && decide (d ≤ fim) && (match l with
    | .sessentaDias => !o.pedidoAte fim
    | .ateApuramento => !o.pedidoAte o.apuramento)

/-- Source: DL 486/1999 [anexo] art. 163 n.ºs 1 b) e 2 (vigor 2022-01-01). Withdrawal communicated on day `d` for an
attributable refusal: until 60 days after the refusal. -/
def resolvePorRecusa (C : Cal) (o : Oferta163) (d : Nat) : Bool :=
  match o.recusa with
  | some (r, imputavel) => o.anunciouAdmissao && imputavel && decide (d ≤ ccEnd C r 60)
  | none => false

/-- Source: DL 486/1999 [anexo] art. 163 n.º 3 (vigor 2022-01-01). Last day for the issuer to return the money: 30 days
after receiving the withdrawal. -/
def fimRestituicao163 (C : Cal) (rececao : Nat) : Nat := ccEnd C rececao 30

/-- FINDING. For a communication within the 60 days, the readings differ exactly when admission was
announced and requested after the result was determined but within the 60 days: n.º 1 a) gives
the right, and n.º 2 (first reading) takes it away. -/
theorem resolucao163_divergencia (C : Cal) (o : Oferta163) (d : Nat)
    (hd : d ≤ ccEnd C o.divulgacao 60) (ha : o.apuramento ≤ o.divulgacao) :
    resolveSemPedido C .sessentaDias o d ≠ resolveSemPedido C .ateApuramento o d ↔
      o.anunciouAdmissao = true ∧
        ∃ p, o.pedido = some p ∧ o.apuramento < p ∧ p ≤ ccEnd C o.divulgacao 60 := by
  have hge := ccEnd_ge C o.divulgacao 60
  cases o with
  | mk an ap dv pe re =>
    cases pe with
    | none => simp [resolveSemPedido, fundamentoA, Oferta163.pedidoAte]
    | some p =>
      simp only [] at *
      cases an <;> simp [resolveSemPedido, fundamentoA, Oferta163.pedidoAte, hd]

/-! ## Arts. 175.º, 176.º-A and 176.º-B: announcement, prospectus, addendum -/

/-- What the bidder did when the decision to launch was taken. -/
structure Anuncio175 where
  enviadoCMVM : Bool
  enviadoVisada : Bool
  /-- sent to the operators of the regulated markets where the securities bid for, or offered as
  consideration, are admitted -/
  enviadoEntidadesGestoras : Bool
  /-- published at once -/
  publicadoDeImediato : Bool
  /-- all this as soon as the decision was taken -/
  logoQueDecidiu : Bool

/-- Source: DL 486/1999 [anexo] art. 175 n.º 1 (vigor 2006-11-07). Duty to send and publish the preliminary
announcement. -/
def cumpreAnuncio175 (a : Anuncio175) : Bool :=
  a.enviadoCMVM && a.enviadoVisada && a.enviadoEntidadesGestoras && a.publicadoDeImediato && a.logoQueDecidiu

/-- Source: DL 486/1999 [anexo] art. 175 n.º 2 b) (vigor 2006-11-07). Days to apply for registration: 20, which the CMVM
may extend up to 60 in exchange offers. `prorrogado` is the total the CMVM granted. -/
def diasRequerer175 (ofertaDeTroca : Bool) (prorrogado : Option Nat) : Nat :=
  if ofertaDeTroca then max 20 (min 60 (prorrogado.getD 20)) else 20

/-- Source: DL 486/1999 [anexo] art. 185-A n.º 5 (vigor 2022-01-01). When the preliminary announcement is published after
an earlier offer was registered, the bidder has eight days to apply for registration. -/
def diasRequerer (aposRegistoDeOutra ofertaDeTroca : Bool) (prorrogado : Option Nat) : Nat :=
  if aposRegistoDeOutra then 8 else diasRequerer175 ofertaDeTroca prorrogado

/-- Source: DL 486/1999 [anexo] art. 185-A n.º 5 (vigor 2022-01-01). In the same case the target has four days for the report
of art. 181.º n.º 1 instead of the ordinary period (`ordinario`). -/
def diasRelatorioVisada (aposRegistoDeOutra : Bool) (ordinario : Nat) : Nat :=
  if aposRegistoDeOutra then 4 else ordinario

/-- Source: DL 486/1999 [anexo] art. 175 n.º 2 (vigor 2006-11-07). Duties created by publishing the announcement on day
`anuncio`: terms not less favourable, application in time, information to the workers. -/
def cumpreObrigacoes175 (C : Cal) (anuncio pedido : Nat) (aposRegistoDeOutra troca : Bool)
    (prorrogado : Option Nat) (termosMenosFavoraveis trabalhadoresInformados : Bool) : Prop :=
  termosMenosFavoraveis = false ∧
  pedido ≤ ccEnd C anuncio (diasRequerer aposRegistoDeOutra troca prorrogado) ∧
  trabalhadoresInformados = true

/-- The items of information of art. 176.º-A n.º 2, by letter. -/
inductive Alinea176A where
  | a | b | c | d | e | f | g | h | i | j | k | l | m | n | o | p | q | r | s | t
  deriving DecidableEq

/-- All the letters. -/
def alineas176A : List Alinea176A :=
  [.a, .b, .c, .d, .e, .f, .g, .h, .i, .j, .k, .l, .m, .n, .o, .p, .q, .r, .s, .t]

/-- Facts of the bid on which a letter depends. -/
structure Contexto176A where
  /-- l): the bidder or a related person (20.º n.º 1) acquired securities of the category in the six months
  before, or undertook to acquire them -/
  aquisicoesSeisMeses : Bool
  /-- o): shareholder agreements of the bidder or related persons with significant influence in the target -/
  acordosParassociais : Bool
  /-- p): agreements of the bidder or related persons with members of the target's bodies -/
  acordosComOrgaos : Bool
  /-- q): the securities are also admitted to a regulated market abroad -/
  admitidosNoEstrangeiro : Bool
  /-- r): rights are removed under the rules of art. 182.º-A -/
  supressaoDeDireitos : Bool
  /-- t): the addressees bear some cost -/
  encargosDosDestinatarios : Bool

/-- Source: DL 486/1999 [anexo] art. 176-A n.º 2 (vigor 2022-01-01). Whether a letter has something to be stated in this bid;
the letters without a condition in their text always do. -/
def exigida176A (x : Contexto176A) : Alinea176A → Bool
  | .l => x.aquisicoesSeisMeses
  | .o => x.acordosParassociais
  | .p => x.acordosComOrgaos
  | .q => x.admitidosNoEstrangeiro
  | .r => x.supressaoDeDireitos
  | .t => x.encargosDosDestinatarios
  | _ => true

/-- Source: DL 486/1999 [anexo] art. 176-A n.º 2 l) (vigor 2022-01-01); DL 47344/1966 [anexo] art.
279 c) (vigor 1900-01-01), counted back. An acquisition on day `d` is within the six months before
the reference date (the text does not name it; `ref` is an input). -/
def aquisicaoADeclarar (d ref : Date) : Prop := d < ref ∧ toDays (mesesAntes ref 6) ≤ toDays d

/-- For a reference date of 31 August, an acquisition of 28 February is stated, and one of the 27th
is not. -/
example :
    aquisicaoADeclarar ⟨2026, 2, 28⟩ ⟨2026, 8, 31⟩ ∧
    ¬ aquisicaoADeclarar ⟨2026, 2, 27⟩ ⟨2026, 8, 31⟩ := by
  unfold aquisicaoADeclarar
  decide

/-- Source: DL 486/1999 [anexo] art. 176-A n.ºs 1 e 2 (vigor 2022-01-01). The prospectus has the required quality
(complete, true, current, clear, objective, lawful) and the minimum content. -/
def prospetoConforme (x : Contexto176A) (qualidade : Bool) (contem : Alinea176A → Bool) : Bool :=
  qualidade && alineas176A.all fun al => !exigida176A x al || contem al

/-- A fact that may call for an addendum. -/
structure Facto176B where
  /-- day on which the deficiency was found, the new fact occurred or the earlier fact became known -/
  dia : Nat
  /-- relevant to the decision of the addressees -/
  relevante : Bool

/-- Source: DL 486/1999 [anexo] art. 176-B n.º 1 (vigor 2022-01-01). Approval of an addendum must be requested at once for a
relevant fact between approval of the prospectus and the end of the offer. -/
def exigeAdenda (aprovacao fimOferta : Nat) (f : Facto176B) : Prop :=
  f.relevante = true ∧ aprovacao ≤ f.dia ∧ f.dia ≤ fimOferta

/-- Source: DL 486/1999 [anexo] art. 176-B n.º 2 (vigor 2022-01-01). Last day to approve the addendum: five working days
from the request, or from the further information asked of the applicant. -/
def fimAprovacaoAdenda (C : Cal) (requerimento : Nat) (informacoes : Option Nat) : Nat :=
  addC C.biz (informacoes.getD requerimento) 5

/-- Source: DL 486/1999 [anexo] art. 176-B n.ºs 3 e 4 (vigor 2022-01-01). The final date stated in the addendum must leave
at least two working days after its disclosure. -/
def dataFinalValida (C : Cal) (divulgacao dataFinal : Nat) : Prop :=
  addC C.biz divulgacao 2 ≤ dataFinal

/-- Source: DL 486/1999 [anexo] art. 176-B n.ºs 3 e 4 (vigor 2022-01-01). Who accepted before the addendum was published may
withdraw until the final date it states, if the fact came before the end of the offer. -/
def podeRevogar176B (aceitacao publicacao fimOferta dataFinal : Nat) (f : Facto176B) (d : Nat) : Prop :=
  aceitacao < publicacao ∧ f.dia ≤ fimOferta ∧ publicacao ≤ d ∧ d ≤ dataFinal

/-! ## Art. 182.º: limits on the powers of the target -/

/-- A bid, as far as art. 182.º is concerned. -/
structure Opa182 where
  /-- securities of the category covered by the bid -/
  visados : Nat
  /-- all the securities of the category -/
  categoria : Nat
  /-- the bidder, or a person controlling it, is not subject to the same rules -/
  semReciprocidade : Bool

/-- Source: DL 486/1999 [anexo] art. 182 n.ºs 1 e 6 (vigor 2022-01-01). The limitation applies to bids for more than one third
of the category, unless the bidder or whoever controls it is not subject to the same rules. -/
def sujeita182 (o : Opa182) : Bool := decide (o.categoria < 3 * o.visados) && !o.semReciprocidade

/-- Source: DL 486/1999 [anexo] art. 182 n.ºs 1 e 2 a) (vigor 2022-01-01). Period of the limitation: from knowledge of the
decision to bid, or receipt of the preliminary announcement if earlier, until the result or an earlier
end of the procedure. -/
def emPeriodo182 (conhecimento rececaoAnuncio apuramento : Nat) (cessacao : Option Nat) (d : Nat) : Prop :=
  min conhecimento rececaoAnuncio ≤ d ∧ d ≤ min apuramento (cessacao.getD apuramento)

/-- An act of the management body (or, in the model of CSC art. 278.º n.º 1 c), of the executive board or the
general and supervisory board: n.º 7). -/
structure Ato182 where
  /-- may relevantly change the net assets; n.º 2 b) always includes issuing shares or securities giving
  right to them, and contracts to sell important parts of the assets -/
  alteracaoRelevante : Bool
  emissaoDeAcoesOuEquiparados : Bool
  alienacaoDeParcelasImportantes : Bool
  gestaoNormal : Bool
  /-- may significantly affect the objectives announced by the bidder -/
  afetaObjetivosDoOferente : Bool
  /-- executes a decision taken before the period that was already partly or wholly executed -/
  decisaoAnteriorJaExecutada : Bool
  /-- fulfils an obligation assumed before knowledge of the bid -/
  obrigacaoAnterior : Bool
  /-- authorized by a general meeting convened only for that purpose during the period -/
  autorizadoPelaAG : Bool
  procuraDeConcorrentes : Bool

/-- Source: DL 486/1999 [anexo] art. 182 n.ºs 1, 2 b) e c), 3 e 7 (vigor 2022-01-01). Acts forbidden during the period. -/
def atoProibido182 (o : Opa182) (a : Ato182) : Bool :=
  sujeita182 o &&
  (a.alteracaoRelevante || a.emissaoDeAcoesOuEquiparados || a.alienacaoDeParcelasImportantes) &&
  !a.gestaoNormal && a.afetaObjetivosDoOferente && !a.decisaoAnteriorJaExecutada &&
  !(a.obrigacaoAnterior || a.autorizadoPelaAG || a.procuraDeConcorrentes)

/-- Matters voted by the general meeting during the period. -/
inductive Assunto182 where
  /-- authorization of acts, n.º 3 b) -/
  | autorizacao
  /-- early distribution of dividends or other income -/
  | distribuicaoAntecipada
  | outro
  deriving DecidableEq

/-- Source: DL 486/1999 [anexo] art. 182 n.º 4 (vigor 2022-01-01). A resolution during the period: the notice needs only 15 days
before the meeting; authorizations and early distributions need the majority for changing the articles.
`maioriaEstatutos` and `maioriaNormal` say whether the votes reach each majority. -/
def deliberacaoValida182 (convocatoria assembleia : Nat) (s : Assunto182)
    (maioriaEstatutos maioriaNormal : Bool) : Bool :=
  decide (convocatoria + 15 ≤ assembleia) &&
  (if s = .outro then maioriaNormal else maioriaEstatutos)

/-- Source: DL 486/1999 [anexo] art. 182 n.º 5 (vigor 2022-01-01). The bidder is liable when the main objective of the decision to
bid was to put the target in this situation. -/
def oferenteResponde182 (objetivoPrincipalParalisar haDano : Bool) : Bool := objetivoPrincipalParalisar && haDano

/-! ## Art. 182.º-A: voluntary suspension of restrictions -/

/-- Clauses of the articles of association adopted under art. 182.º-A n.º 1, with the date of the resolution that
approved or last renewed them. -/
structure Opcao182A where
  /-- a) restrictions on transfer suspended for transfers that result from accepting the bid -/
  transmissao : Bool
  /-- b) restrictions on voting suspended in the meeting of art. 182.º n.º 3 b) -/
  voto : Bool
  /-- c) with 75 %, no restrictions against the bidder and no special rights over the management body -/
  apos75 : Bool
  /-- n.º 3: not for bidders outside the same rules -/
  excluiSemReciprocidade : Bool
  deliberacao : Date

/-- Who bids and for what company. -/
structure Caso182A where
  leiPessoalPortuguesa : Bool
  /-- issuer of shares admitted to a regulated market -/
  cotada : Bool
  /-- a Member State holds securities of the target that give it special rights -/
  estadoComDireitosEspeciais : Bool
  semReciprocidade : Bool

/-- Source: DL 486/1999 [anexo] art. 182-A n.º 7 (vigor 2022-01-01). The clauses last at most 18 months, and are renewed by a
new resolution. -/
def clausulasVigentes (C : Cal) (o : Opcao182A) (d : Nat) : Bool :=
  decide (o.deliberacao.toDays ≤ d) && decide (d ≤ fimMeses C o.deliberacao 18)

/-- Source: DL 486/1999 [anexo] art. 182-A n.ºs 1, 3, 7 e 8 (vigor 2022-01-01). Whether the clauses operate against this bidder on
day `d`. The exclusion of n.º 3 is open to listed companies. -/
def regimeOpera (C : Cal) (o : Opcao182A) (x : Caso182A) (d : Nat) : Bool :=
  x.leiPessoalPortuguesa && !x.estadoComDireitosEspeciais && clausulasVigentes C o d &&
  !(x.cotada && o.excluiSemReciprocidade && x.semReciprocidade)

/-- Restrictions on which the clauses bear. -/
inductive Restricao182A where
  /-- transfer, on accepting the bid -/
  | transmissaoNaAceitacao
  /-- voting, in the meeting of art. 182.º n.º 3 b) -/
  | votoNaAssembleia182
  /-- transfer or voting, against the bidder after the bid -/
  | contraOferenteDepois
  /-- special rights to appoint or remove members of the management body -/
  | direitosEspeciaisDesignacao

/-- Source: DL 486/1999 [anexo] art. 182-A n.º 1 (vigor 2022-01-01). Whether a restriction is without effect. `votos` out of
`total` is the share of the voting capital reached after the bid (at least 75 % for al. c)). -/
def semEfeito182A (C : Cal) (o : Opcao182A) (x : Caso182A) (d votos total : Nat) : Restricao182A → Bool
  | .transmissaoNaAceitacao => regimeOpera C o x d && o.transmissao
  | .votoNaAssembleia182 => regimeOpera C o x d && o.voto
  | .contraOferenteDepois | .direitosEspeciaisDesignacao =>
      regimeOpera C o x d && o.apos75 && decide (75 * total ≤ 100 * votos)

/-- The whole option of n.º 1 is exercised and in force. -/
def opcaoIntegral (C : Cal) (o : Opcao182A) (d : Nat) : Bool :=
  o.transmissao && o.voto && o.apos75 && clausulasVigentes C o d

/-- Source: DL 486/1999 [anexo] art. 182-A n.ºs 2 e 8 (vigor 2022-01-01). Whether the articles may require `num/den` of the votes
cast to change or remove the restrictions: listed companies that do not exercise the whole option may
not ask for more than 75 %. -/
def quorumAdmissivel (C : Cal) (o : Opcao182A) (x : Caso182A) (d num den : Nat) : Bool :=
  !(x.leiPessoalPortuguesa && x.cotada) || x.estadoComDireitosEspeciais || opcaoIntegral C o d ||
  decide (100 * num ≤ 75 * den)

/-- A quorum above 75 % that rested on the whole option becomes inadmissible when the 18 months end
without renewal. -/
theorem quorum_regressa_ao_teto (C : Cal) (o : Opcao182A) (x : Caso182A) (d num den : Nat)
    (hx : x.leiPessoalPortuguesa = true ∧ x.cotada = true ∧ x.estadoComDireitosEspeciais = false)
    (hq : 75 * den < 100 * num) (hd : fimMeses C o.deliberacao 18 < d) :
    quorumAdmissivel C o x d num den = false := by
  obtain ⟨h1, h2, h3⟩ := hx
  have h4 : ¬ d ≤ fimMeses C o.deliberacao 18 := by omega
  have h5 : ¬ 100 * num ≤ 75 * den := by omega
  simp [quorumAdmissivel, opcaoIntegral, clausulasVigentes, h1, h2, h3, h4, h5]

/-- Within the ceiling, a holder of 75 % of all the votes always has enough to remove the restrictions,
whatever the attendance: the same figure as in n.º 1 c). -/
theorem setenta_e_cinco_remove (num den votos emitidos total : Nat)
    (hq : 100 * num ≤ 75 * den) (he : emitidos ≤ total) (hv : 75 * total ≤ 100 * votos) :
    num * emitidos ≤ votos * den := by
  have h1 : 100 * num * emitidos ≤ 75 * den * total := Nat.mul_le_mul hq he
  have h2 : 75 * total * den ≤ 100 * votos * den := Nat.mul_le_mul_right den hv
  have e1 : 100 * num * emitidos = 100 * (num * emitidos) := Nat.mul_assoc ..
  have e2 : 75 * den * total = 75 * total * den := Nat.mul_right_comm ..
  have e3 : 100 * votos * den = 100 * (votos * den) := Nat.mul_assoc ..
  omega

/-- Source: DL 486/1999 [anexo] art. 182-A n.ºs 4 e 5 (vigor 2022-01-01). The bidder answers for damage from suspending a
shareholders' agreement wholly disclosed by the date of the preliminary announcement, but not towards
shareholders who voted for the change of the articles or persons related to them (art. 20.º). -/
def oferenteResponde182A (divulgadoIntegralmente : Option Nat) (anuncio : Nat)
    (votouAFavorOuRelacionado haDano : Bool) : Bool :=
  haDano && !votouAFavorOuRelacionado && (match divulgadoIntegralmente with
    | some d => decide (d ≤ anuncio)
    | none => false)

/-! ## Arts. 183.º, 185.º, 185.º-A and 186.º: period and competing bids -/

/-- Source: DL 486/1999 [anexo] art. 183 n.º 1 (vigor 1900-01-01). The period of the bid is from 2 to 10 weeks. -/
def prazoOpaValido (inicio fim : Nat) : Prop := inicio + 14 ≤ fim ∧ fim ≤ inicio + 70

instance (i f : Nat) : Decidable (prazoOpaValido i f) := inferInstanceAs (Decidable (_ ∧ _))

/-- Source: DL 486/1999 [anexo] art. 183 n.º 2 (vigor 1900-01-01). The CMVM, on its own initiative or at the bidder's request, may extend
the bid after a revision, when a competing bid is launched or when the addressees' interests justify it. -/
def podeProrrogar183 (revisao ofertaConcorrente protecaoDosDestinatarios : Bool) : Bool :=
  revisao || ofertaConcorrente || protecaoDosDestinatarios

/-- Terms of a bid that count for the comparison. -/
structure Termos where
  /-- consideration per security -/
  contrapartida : Nat
  quantidade : Nat
  /-- minimum number of acceptances or votes on which the bid depends, if any -/
  minimoAceitacoes : Option Nat

/-- Source: DL 486/1999 [anexo] art. 185 n.º 3 (vigor 2022-01-01). Terms of a competing bid compared with the one announced before:
consideration at least 2 % higher, not fewer securities, and no higher condition of acceptance, unless
the votes already held by the bidder and related persons justify it. -/
def termosConcorrentes (anterior nova : Termos) (minimoJustificadoPelosVotos : Bool) : Prop :=
  102 * anterior.contrapartida ≤ 100 * nova.contrapartida ∧
  anterior.quantidade ≤ nova.quantidade ∧
  (nova.minimoAceitacoes.getD 0 ≤ anterior.minimoAceitacoes.getD 0 ∨ minimoJustificadoPelosVotos = true)

/-- Source: DL 486/1999 [anexo] art. 185 n.ºs 1, 2 e 3 (vigor 2022-01-01). Whether another bid for listed securities of the same category may
be made after the preliminary announcement of the first. A person related to an earlier bidder (20.º n.º 1) needs an
authorization, which supposes that the relation ends before registration. -/
def podeLancarConcorrente (anuncioAnteriorPublicado admitidosEMesmaCategoria : Bool)
    (relacionadoComOferenteAnterior relacaoCessaAntesDoRegisto autorizacaoCMVM : Bool)
    (anterior nova : Termos) (justificado : Bool) : Prop :=
  (anuncioAnteriorPublicado = true ∧ admitidosEMesmaCategoria = true) →
    (relacionadoComOferenteAnterior = true → relacaoCessaAntesDoRegisto = true ∧ autorizacaoCMVM = true) ∧
    termosConcorrentes anterior nova justificado

/-- Source: DL 486/1999 [anexo] art. 185 n.º 7 (vigor 2022-01-01). The target must give every bidder the information it gives to one of
them. -/
def igualdadeDeInformacao {Info : Type} [DecidableEq Info] (prestada : List (List Info)) : Bool :=
  prestada.all fun a => prestada.all fun b => a.all fun i => b.contains i

/-- A bid that competes with one under the limits of art. 182.º n.º 1 also passes the one-third mark, so only
the reciprocity exception can free the target from them. -/
theorem concorrente_acima_de_um_terco (a n : Termos) (j : Bool) (cat : Nat)
    (h : termosConcorrentes a n j) (ha : cat < 3 * a.quantidade) :
    sujeita182 ⟨n.quantidade, cat, false⟩ = true := by
  have := h.2.1
  simp [sujeita182]; omega

/-- Source: DL 486/1999 [anexo] art. 185-A n.º 1 (vigor 2022-01-01). When a later voluntary bid may be registered, once one is
registered: until the end of the fifth working day before the end of that bid (al. a)), or
after its result (al. b)). `fim` is the last day of the registered bid. -/
def registoConcorrentePermitido (C : Cal) (registo fim apuramento : Nat) : Prop :=
  ateUtilAnterior C 5 registo fim ∨ apuramento < registo

/-- Source: DL 486/1999 [anexo] art. 185-A n.º 2 a) (vigor 2022-01-01). Bids registered under al. a) share the last day, and each has the
minimum period of art. 183.º n.º 1. -/
def prazosCoincidentes (inicio1 fim1 inicio2 fim2 : Nat) : Prop :=
  fim1 = fim2 ∧ inicio1 + 14 ≤ fim1 ∧ inicio2 + 14 ≤ fim2

/-- Source: DL 486/1999 [anexo] art. 185-A n.º 2 b) (vigor 2022-01-01). With bids registered under al. a), acceptances may be
withdrawn until the last day; otherwise art. 126.º n.º 2 applies. -/
def podeRevogarNaOpa (concorrentesNaAlineaA : Bool) (fim : Nat) (docs : Option Nat) (d : Nat) : Prop :=
  if concorrentesNaAlineaA then d ≤ fim else podeRevogar126 fim docs d

/-- Source: DL 486/1999 [anexo] art. 185-A n.º 2 c) (vigor 2022-01-01). Who accepted a bid that cannot be settled may, in the two working
days after the result, accept one that can. -/
def podeMudarDeOferta (C : Cal) (aceiteLiquidavel outraLiquidavel : Bool) (apuramento d : Nat) : Prop :=
  aceiteLiquidavel = false ∧ outraLiquidavel = true ∧ apuramento < d ∧ d ≤ addC C.biz apuramento 2

/-- Source: DL 486/1999 [anexo] art. 185-A n.º 3 (vigor 2022-01-01). A bidder to be registered under al. b) must tell the market the final terms, the state
of the facts on which the launch depends and an estimate, until the fifth working day before the end. -/
def cumpreInformacaoAoMercado (C : Cal) (fim : Nat) (termosDefinitivos estadoDosFactos : Option Nat) : Prop :=
  (∃ t, termosDefinitivos = some t ∧ ateUtilAnterior C 5 t fim) ∧
  (∃ f, estadoDosFactos = some f ∧ ateUtilAnterior C 5 f fim)

/-- Source: DL 486/1999 [anexo] art. 185-A n.º 4 (vigor 2022-01-01). Days on which the preliminary announcement of a voluntary bid for the same category is
forbidden: after the fifth working day before the end of the registered bid (until its result). -/
def anuncioProibido (C : Cal) (voluntaria : Bool) (fim apuramento d : Nat) : Prop :=
  voluntaria = true ∧ ¬ ateUtilAnterior C 5 d fim ∧ d ≤ apuramento

/-- Source: DL 486/1999 [anexo] art. 185-A n.º 6 (vigor 2022-01-01). The bidder is liable when the main objective of the decision to bid was to
frustrate the registered one. -/
def oferenteResponde185A (objetivoPrincipalFrustrar haDano : Bool) : Bool := objetivoPrincipalFrustrar && haDano

/-- A competing bid registered in time, but less than 14 days before the end of the first, cannot
share its last day: the common end (`f`) is later, so the first must be extended. -/
theorem registo_tardio_obriga_a_prorrogar (i1 fim1 registo i2 f : Nat) (hi : registo ≤ i2)
    (hr : fim1 < registo + 14) (h : prazosCoincidentes i1 f i2 f) : fim1 < f := by
  have := h.2.2; omega

/-- If the first bid already had the maximum of ten weeks, the common end exceeds that maximum. -/
theorem registo_tardio_excede_dez_semanas (i1 registo i2 f : Nat) (hi : registo ≤ i2)
    (hr : i1 + 70 < registo + 14) (h : prazosCoincidentes i1 f i2 f) : ¬ prazoOpaValido i1 f := by
  have := h.2.2
  intro hv; have := hv.2; omega

/-- The case exists: with no holidays, registration one week before the end is in time. -/
theorem registo_tardio_existe :
    registoConcorrentePermitido ⟨fun _ => false, fun _ => false, fun _ => false⟩ 75 82 83 ∧ 82 < 75 + 14 := by
  refine ⟨Or.inl ?_, by omega⟩
  decide

/-- Source: DL 486/1999 [anexo] art. 186 (vigor 2022-01-01). For the 12 months after the result is published or the registration procedure
is extinguished (`facto`), the bidder and related persons (20.º n.º 1) may not launch, directly or through or for
others, any takeover bid for securities of the category (or giving right to them), unless authorized
by the CMVM to protect the target or the addressees. -/
def proibido186 (facto lancamento : Date) (oferenteOuRelacionado mesmaCategoria autorizadaCMVM : Bool) : Prop :=
  facto < lancamento ∧ lancamento ≤ addMonths facto 12 ∧
  oferenteOuRelacionado = true ∧ mesmaCategoria = true ∧ autorizadaCMVM = false

/-! ## Art. 189.º: derogations from the duty to bid -/

/-- How the threshold of art. 187.º was passed. -/
inductive Causa189 where
  /-- a) a bid: for the totality, without a maximum, at least `contrapartida` against the highest price paid and the
  weighted average price of the six months before its preliminary announcement, and meeting the
  other requirements of art. 188.º -/
  | opa (totalidade semMaximo : Bool) (contrapartida maiorPreco precoMedio : Cents) (outrosRequisitos188 : Bool)
  /-- b) measures to recover a company in economic difficulty under a scheme provided by law, including
  resolution measures and powers -/
  | recuperacao
  /-- c) merger; whether the resolution states that a new controlling position will result -/
  | fusao (constaNovaPosicaoDeDominio : Bool)
  /-- d) inheritance or legacy; whether the articles of association provide for such transfers -/
  | sucessao (previstaNosEstatutos : Bool)
  | outra

/-- Source: DL 486/1999 [anexo] art. 189 n.º 1 (vigor 2025-01-11). Cases in which the duty of art. 187.º does not apply. -/
def fundamento189 : Causa189 → Bool
  | .opa tot semMax c p m outros => tot && semMax && decide (minPrice p m ≤ c) && outros
  | .recuperacao => true
  | .fusao consta => consta
  | .sucessao prevista => prevista
  | .outra => false

/-- Source: DL 486/1999 [anexo] art. 189 n.ºs 2 e 4 (vigor 2025-01-11). The derogation is declared by the CMVM at the request of the interested party; for a
bid (al. a)) it is requested with the application for registration and declared by the time of registration. -/
def derrogado189 (c : Causa189) (pedidoDeRegisto registo requerida declarada : Option Nat) : Bool :=
  fundamento189 c && (match requerida, declarada with
    | some q, some s => (match c with
        | .opa .. => (match pedidoDeRegisto, registo with
            | some p, some r => q == p && decide (s ≤ r)
            | _, _ => false)
        | _ => true)
    | _, _ => false)

/-- Duty of art. 187.º n.º 1 for `v` votes out of `c`, unless derogated (187.º n.º 2, proof that there is no
dominant influence, is the input `semInfluencia`). -/
def deveLancar187 (v c : Nat) (derrogado semInfluencia : Bool) : Prop :=
  (Exceeds v c ⟨1, 3⟩ ∨ Exceeds v c ⟨1, 2⟩) ∧ derrogado = false ∧ semInfluencia = false

/-- FINDING. A bidder who passes one third of the votes through a partial bid has no derogation,
whatever the CMVM declares, so must bid at once for the totality; and for the 12 months after the
result art. 186.º forbids that very bid, unless the CMVM authorizes it. -/
theorem dever187_proibido_por_186 (v c : Nat) (contr p m : Cents) (sm o : Bool) (pr re rq de : Option Nat)
    (hv : c < 3 * v) (resultado lancamento : Date)
    (h1 : resultado < lancamento) (h2 : lancamento ≤ addMonths resultado 12) :
    deveLancar187 v c (derrogado189 (.opa false sm contr p m o) pr re rq de) false ∧
    proibido186 resultado lancamento true true false := by
  refine ⟨⟨Or.inl ?_, ?_, rfl⟩, h1, h2, rfl, rfl, rfl⟩
  · simp only [Exceeds]; omega
  · simp [derrogado189, fundamento189]

/-! ## Arts. 200.º-A, 201.º-A and 209.º: trading venues -/

/-- Instruments, as far as art. 200.º-A distinguishes them. -/
inductive Instrumento where
  /-- debt instruments, including securitized bonds; whether the issuer is sovereign (n.º 9 b)) and whether there
  is a liquid market (n.º 9 c)) -/
  | divida (emitenteSoberano mercadoLiquido : Bool)
  | licencaDeEmissao
  /-- derivative; whether declared subject to the clearing obligation under EU law -/
  | derivado (compensacaoObrigatoria : Bool)
  | outro

/-- Source: DL 486/1999 [anexo] art. 200-A n.º 1 (vigor 2022-01-01). An organized trading system: multilateral, neither a regulated
market nor a multilateral trading system, where third-party interests in debt instruments, emission
allowances or derivatives can interact with a view to contracts. -/
def sistemaOrganizado (multilateral mercadoRegulamentado negociacaoMultilateral interessesDeTerceiros : Bool)
    (i : Instrumento) : Bool :=
  multilateral && !mercadoRegulamentado && !negociacaoMultilateral && interessesDeTerceiros &&
  (match i with
    | .outro => false
    | _ => true)

/-- Issuers of debt listed in n.º 9 b), and others. -/
inductive Emitente where
  | uniaoEuropeia
  /-- Member State, including a department, agency or special purpose vehicle of it -/
  | estadoMembro
  | membroDeFederacao
  /-- special purpose vehicle of several Member States -/
  | veiculoDeVariosEstados
  /-- international financial institution: number of Member States that set it up, and whether it exists to
  raise funds and assist members with severe financing problems -/
  | instituicaoInternacional (estadosMembros : Nat) (assistenciaFinanceira : Bool)
  | bancoEuropeuDeInvestimento
  | outro

/-- Source: DL 486/1999 [anexo] art. 200-A n.º 9 b) (vigor 2022-01-01). Sovereign issuers. -/
def soberano : Emitente → Bool
  | .instituicaoInternacional n a => decide (2 ≤ n) && a
  | .outro => false
  | _ => true

/-- Source: DL 486/1999 [anexo] art. 200-A n.º 9 a) (vigor 2022-01-01). Matched principal trading: the operator stands between buyer and
seller, never exposed to market risk, both sides at once or as soon as technically possible, with no
gain or loss except a fee disclosed beforehand. -/
def transacaoSimultanea (interposta expostaAoRisco simultaneaOuLogoQuePossivel : Bool)
    (ganhoDeSpread : Int) (comissaoDivulgadaAntes : Bool) : Bool :=
  interposta && !expostaAoRisco && simultaneaOuLogoQuePossivel && ganhoDeSpread == 0 && comissaoDivulgadaAntes

/-- Whose own portfolio is used against the client's order. -/
inductive Carteira where
  | daEntidadeGestora
  | deEntidadeDoGrupo
  deriving DecidableEq

/-- Source: DL 486/1999 [anexo] art. 200-A n.ºs 4 e 6 (vigor 2022-01-01). Whether a client's order may be executed against an own portfolio: never that of
another entity of the group; that of the operator only if it is an intermediary authorized to deal on own
account and (a) for sovereign debt without a liquid market or (b) in matched principal trading the
client expressly authorized, outside derivatives subject to clearing. -/
def execucaoContraCarteira (c : Carteira) (autorizadaContaPropria simultanea clienteAutorizou : Bool)
    (i : Instrumento) : Bool :=
  c == .daEntidadeGestora && autorizadaContaPropria &&
  ((match i with
      | .divida true false => true
      | _ => false) ||
   (simultanea && clienteAutorizou && (match i with
      | .derivado true => false
      | _ => true)))

/-- Source: DL 486/1999 [anexo] art. 200-A n.º 5 (vigor 2022-01-01). Forbidden combinations: the same entity also internalizes systematically;
links that let orders interact with a systematic internalizer or with another organized system. -/
def combinacaoProibida (mesmaEntidadeInternaliza ligacaoAInternalizador ligacaoAOutroOrganizado : Bool) : Bool :=
  mesmaEntidadeInternaliza || ligacaoAInternalizador || ligacaoAOutroOrganizado

/-- Holding of one entity in the other, direct or indirect, as `x` out of `total`. -/
structure Participacao where
  votos : Nat
  totalVotos : Nat
  capital : Nat
  totalCapital : Nat

/-- 20 % or more of the votes or of the capital. -/
def Participacao.vinteOuMais (p : Participacao) : Bool :=
  decide (20 * p.totalVotos ≤ 100 * p.votos) || decide (20 * p.totalCapital ≤ 100 * p.capital)

/-- Source: DL 486/1999 [anexo] art. 200-A n.º 8 (vigor 2022-01-01). The operator may hire an intermediary as independent market maker only if
there is no control or group relation and neither holds 20 % or more of the other. -/
def podeContratarCriadorDeMercado (atuaIndependente dominioOuGrupo : Bool)
    (gestoraNoIntermediario intermediarioNaGestora : Participacao) : Bool :=
  atuaIndependente && !dominioOuGrupo && !gestoraNoIntermediario.vinteOuMais && !intermediarioNaGestora.vinteOuMais

/-- Source: DL 486/1999 [anexo] art. 201-A n.º 8 (vigor 2026-09-01). An issuer is a small or medium-sized company if its average market capitalization, on
the closing prices of the three previous calendar years, is under 200 000 000 €, and it meets EU law. -/
def pme201A (cap1 cap2 cap3 : Cents) (requisitosUE : Bool) : Bool :=
  decide ((cap1 : Int) + cap2 + cap3 < 3 * 20000000000) && requisitosUE

/-- Issuers with instruments admitted: how many are SMEs. -/
structure Emitentes where
  pme : Nat
  total : Nat

/-- What art. 201.º-A n.º 2 checks. -/
structure Registo201A where
  /-- at the date of registration -/
  noRegisto : Emitentes
  /-- in each calendar year after it -/
  anosSeguintes : List Emitentes
  /-- b) criteria for initial and continuing admission -/
  criteriosAdmissao : Bool
  /-- c) enough published information on initial admission, based on a suitable document or prospectus -/
  informacaoAdmissao : Bool
  /-- d) periodic financial reports -/
  relatoriosPeriodicos : Bool
  /-- e) issuers, managers and related persons meet the market abuse duties -/
  deveresAbusoDeMercado : Bool
  /-- f) regulatory information kept and disclosed -/
  informacaoConservadaEDivulgada : Bool
  /-- g) systems against market abuse -/
  sistemasDeteccao : Bool

/-- Further requirements for a segment (n.º 2 h)). -/
structure Segmento201A where
  claramenteSeparado : Bool
  transacoesDistinguidas : Bool
  /-- gives the CMVM, on request, the list of instruments and other information -/
  listaAPedidoDaCMVM : Bool

/-- "Pelo menos 50 %" of the issuers. -/
def metadePME (e : Emitentes) : Bool := decide (50 * e.total ≤ 100 * e.pme)

/-- Source: DL 486/1999 [anexo] art. 201-A n.ºs 1 e 2 (vigor 2026-09-01). Requirements to register, and keep registered, a multilateral trading system for growing SMEs
(`seg = none`) or a segment of one (`seg = some _`), at the request of the operator of a system
established in Portugal. -/
def registavel201A (estabelecidoEmPortugal : Bool) (r : Registo201A) (seg : Option Segmento201A) : Bool :=
  estabelecidoEmPortugal && metadePME r.noRegisto && r.anosSeguintes.all metadePME &&
  r.criteriosAdmissao && r.informacaoAdmissao && r.relatoriosPeriodicos && r.deveresAbusoDeMercado &&
  r.informacaoConservadaEDivulgada && r.sistemasDeteccao &&
  (match seg with
    | none => true
    | some s => s.claramenteSeparado && s.transacoesDistinguidas && s.listaAPedidoDaCMVM)

/-- Source: DL 486/1999 [anexo] art. 201-A n.º 6 (vigor 2026-09-01). The instruments may also be traded on another venue if the issuer was
told beforehand and did not object. -/
def podeNegociarNoutraPlataforma (emitenteInformadoAntes emitenteObjetou : Bool) : Bool :=
  emitenteInformadoAntes && !emitenteObjetou

/-- Source: DL 486/1999 [anexo] art. 201-A n.º 7 (vigor 2026-09-01). The issuer may have further governance or disclosure duties (of which it
is informed) only when the other venue is not a system or segment for growing SMEs. -/
def obrigacoesAdicionaisPossiveis (outraEhDePMEEmCrescimento : Bool) : Bool := !outraEhDePMEEmCrescimento

/-- Kinds of venue. -/
inductive Plataforma where
  | mercadoRegulamentado | negociacaoMultilateral | negociacaoOrganizado
  deriving DecidableEq

/-- Rules of a venue, as art. 209.º asks for them. -/
structure Regras209 where
  transparentes : Bool
  naoDiscriminatorias : Bool
  criteriosObjetivos : Bool
  /-- cover admission or selection, access of members, operations and offers, trading and execution, duties of
  members, technical operations with emergency measures -/
  materiasAaF : Bool
  execucaoNaoDiscricionaria : Bool

/-- Source: DL 486/1999 [anexo] art. 209 n.ºs 1 e 2 (vigor 2026-09-01). Rules the operator must adopt; non-discretionary execution is required only in regulated
markets and multilateral systems. -/
def regrasConformes (p : Plataforma) (r : Regras209) : Bool :=
  r.transparentes && r.naoDiscriminatorias && r.criteriosObjetivos && r.materiasAaF &&
  (p == .negociacaoOrganizado || r.execucaoNaoDiscricionaria)

/-- Rules or changes may take effect on day `vigor` if sent to the CMVM, with a short explanation,
at least 15 working days before, and disclosed with the date of effect. The 15 days count back from
`vigor`: they run from the day of sending, which counts, to its eve («com antecedência mínima de 15
dias úteis face à data de entrada em vigor pretendida»).

Source: DL 486/1999 [anexo] art. 209 n.ºs 3 e 6 (vigor 2026-09-01); DL 4/2015 [anexo] art. 87 b), c)
(vigor 1900-01-01), counted back. -/
def entradaEmVigorRegular (C : Cal) (comunicacao vigor : Nat)
    (analiseExplicativa divulgadasComData : Bool) : Prop :=
  addC C.biz (comunicacao - 1) 15 < vigor ∧ analiseExplicativa = true ∧ divulgadasComData = true

/-- For effect on Friday 20 March 2026, Sunday the 1st is too late and Friday 27 February is in
time. -/
example :
    ¬ entradaEmVigorRegular pt (toDays ⟨2026, 3, 1⟩) (toDays ⟨2026, 3, 20⟩) true true ∧
    entradaEmVigorRegular pt (toDays ⟨2026, 2, 27⟩) (toDays ⟨2026, 3, 20⟩) true true := by
  unfold entradaEmVigorRegular; decide +kernel

/-- The 15 working days take at least 19 calendar days, for every calendar of holidays. -/
theorem regras_dezanove_dias (C : Cal) (c v : Nat) (a b : Bool) (h : entradaEmVigorRegular C c v a b) :
    c + 19 ≤ v := by
  have h1 := (bizW_bounds (c - 1) 15 (by omega)).1
  have h2 := addC_sub C.biz bizW (biz_sub_bizW C) (c - 1) 15
  unfold entradaEmVigorRegular at h
  omega

/-! ## Arts. 218.º, 224.º and 227.º -/

/-- Agreements between operators of regulated markets. -/
inductive Acordo218 where
  /-- n.º 1: between operators in Portugal, for links of information or operation -/
  | entrePortuguesas
  /-- n.º 2: with an operator of another State. Whether it is in the European Union, whether its market has
  standards similar to the Portuguese for admission and public information, and whether other requirements
  protecting investors are assured -/
  | comOutroEstado (uniaoEuropeia exigenciaSimilar outraProtecao : Bool)

/-- Source: DL 486/1999 [anexo] art. 218 n.º 1 (vigor 2007-11-01). Links between Portuguese markets may be agreed when the good functioning of the markets and
the interests of investors advise it. -/
def podeLigar218 (bomFuncionamento interesseDosInvestidores : Bool) : Bool :=
  bomFuncionamento && interesseDosInvestidores

/-- Source: DL 486/1999 [anexo] art. 218 n.º 3 (vigor 2007-11-01). The CMVM may oppose only an agreement with a market outside the European Union, without similar
standards and without other protection of investors, and within 15 days of the prior communication. -/
def podeOpor218 (C : Cal) (comunicacao d : Nat) : Acordo218 → Bool
  | .entrePortuguesas => false
  | .comOutroEstado ue similar outra =>
      !ue && !similar && !outra && decide (comunicacao ≤ d) && decide (d ≤ cpaEnd C false comunicacao 15)

/-- Source: DL 486/1999 [anexo] art. 224 n.º 1 (vigor 2022-01-01). The membership rules must allow remote access by investment firms and credit institutions authorized in other Member
States, unless the trading procedures require physical presence. -/
def acessoRemotoDevido (empresaOuInstituicaoAutorizadaNoutroEstadoMembro exigePresencaFisica : Bool) : Bool :=
  empresaOuInstituicaoAutorizadaNoutroEstadoMembro && !exigePresencaFisica

/-- Source: DL 486/1999 [anexo] art. 224 n.ºs 2 e 3 (vigor 2022-01-01). The operator tells the CMVM the Member State where it intends to offer remote access; the CMVM has one month
from that communication to pass it on to the authority of that State. This is the last day. -/
def fimTransmissao224 (C : Cal) (comunicacao : Date) : Nat := fimMeses C comunicacao 1

/-- A request to admit securities to a regulated market. -/
structure Admissao227 where
  /-- n.º 1: content and form of the securities comply with the law that governs them -/
  conformesAoDireitoAplicavel : Bool
  /-- n.º 1: otherwise issued in accordance with the issuer's personal law -/
  emitidosConformeLeiPessoal : Bool
  /-- n.º 3 a) -/
  emitenteConstituidoEFuncionaConformeLei : Bool
  /-- n.º 3 b) -/
  situacaoEconomicaCompativel : Bool
  /-- n.º 4 a) -/
  indicaMeiosDeInformacao : Bool
  /-- n.º 4 b): the participant in a settlement system is identified -/
  indicaParticipanteLiquidacao : Bool
  /-- n.º 4 b): it was possible to identify it -/
  indicacaoPossivel : Bool
  /-- n.º 6, for shares: definitive registration of the incorporation or capital increase -/
  acoes : Bool
  inscricaoDefinitiva : Bool
  /-- whether the registration was already published -/
  publicada : Bool

/-- Source: DL 486/1999 [anexo] art. 227 n.ºs 1, 3, 4 e 6 (vigor 2022-01-01). Conditions for admission to trading. Publication of the registration is not
needed, so `publicada` is not used. -/
def admissivel227 (a : Admissao227) : Bool :=
  a.conformesAoDireitoAplicavel && a.emitidosConformeLeiPessoal &&
  a.emitenteConstituidoEFuncionaConformeLei && a.situacaoEconomicaCompativel &&
  a.indicaMeiosDeInformacao && (a.indicaParticipanteLiquidacao || !a.indicacaoPossivel) &&
  (!a.acoes || a.inscricaoDefinitiva)

/-- Source: DL 486/1999 [anexo] art. 227 n.º 5 (vigor 2022-01-01). The issuer must request the admission of new shares of a category already admitted within 90 days
of their issue. -/
def pedidoEmTempo227 (C : Cal) (categoriaJaAdmitida : Bool) (emissao pedido : Nat) : Prop :=
  categoriaJaAdmitida = true → pedido ≤ ccEnd C emissao 90

end Law.Acts.DL_486_1999.P003
