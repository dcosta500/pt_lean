import Law.Common
import Law.Prazos.Auxiliares

/-!
# DL 109-H/2021 (Regime das Empresas de Investimento, RGEI), batch 019

## Articles formalized
Decree: 16 (transitional rules for procedures on investment firms: transfer to the CMVM, conversion of pending
requests, halved deadlines, 6 and 3 months to adapt statutes and firm name, emolument exemption), 17 (large investment
firms: 30 thousand million euros, applications before 25 Dec 2019, 30 days to apply as credit institution),
18 (suspension of the execution-quality reports until 28 Feb 2023), 19 (switch to electronic information, 8 weeks
notice, opt-out).
Annex (RGEI): 3 (initial capital 750 000 / 75 000 / 150 000 €), 5 (when the CRR/CRD regime applies: 15 and 5 thousand
million euros, group aggregation, 2 months), 6 (CMVM decision to apply the credit-institution requirements, 5 thousand
million, lapse), 7 (definitions: "principalmente" > 50 %, participação qualificada 10 %, relação estreita 20 %),
10 (prior consultation of supervisors, 2 months), 11 (decision in 2 months, capped at 6 months from the initial
request), 13 (lapse after 12 months, extension up to 6), 14 (revocation grounds, 6 months without activity),
15 (change of scope: 2 months, non-opposition in 30 + 30 days), 19 (branch notification elements, 1 month notice of
changes), 20 (CMVM passes the notification on within 3 months, only if favourable), 22 (start of the branch: host
communication or 2 months), 24 (services without establishment: 1 month), 31 (incoming EU branch: 2 months, silence,
30 days notice of changes), 37 (third-country branch: decision in 6 months, annual report in the first semester).

## Modelling choices and readings
* Money in cents (`Law.Common`), shares in milli-percent. Months are counted with `Law.Prazos.addMonths`
  (CC 279 c)); days with `Date.addDays`; the CC 279 e) transfer of an end falling on a holiday is
  applied only to the lapse of annex art. 13 (`lapsesAt`).
* Annex art. 13: the period to start activity is counted from date to date, the extension is added
  first, and the authorisation lapses once the last day has passed; that day moves from a Sunday or
  holiday to the next working day (DL 47344/1966 [anexo] arts. 279 c), e) and 296). The other
  reading: it does not move.
  Judgments ("risco sistémico", "devidamente fundamentado", "o interesse dos investidores … o justificar") are `Bool`
  inputs.
* Dates of the decree read from the DB: publication 2021-12-10 (DR header), entry into force 2022-02-01
  (art. 23 n.º 1), arts. 18 and 19 on 2022-02-28 (art. 23 n.º 2 a)).
* Annex 3 n.º 1: the "e" in a) and b) is read enumeratively (any one of the listed services triggers the alínea): read
  cumulatively b) would require all five services at once. Under this reading the OTF clause of a) is redundant
  (`otf_clause_redundant`); the cumulative reading of a) puts a pure own-account dealer at 150 000 € instead of
  750 000 € (`art3_readings_differ`). Overlapping alíneas give the highest floor ("não pode ser inferior a").
* Annex 3 n.º 1 c) "atividades ou serviços não referidos nas alíneas anteriores": read per activity, a firm offering
  only b)-services but authorised to hold client assets has no floor at all (`art3_activity_reading_gap`); read per
  situation (the natural reading, and the one used) it falls in c). Recorded as a note, not a finding.
* Annex 5 n.º 2 b): the group sum includes every member (the firm itself included) that individually has < 15 thousand
  million and deals on own account / underwrites, excluding non-EU subsidiaries. A single-member group never meets it
  (`art5_group_single_member`). Annex 5 n.º 2 c) repeats the 5 thousand million threshold that annex 6 n.º 1 already
  requires for the decision (`art5_c_threshold_redundant`): harmless redundancy.
* Annex 11: the 2 months run from the request or from the last complementary information; the deadline is the earlier
  of that and initial + 6 months. Decree 16 n.º 3 b) "reduzidos para metade": 1 and 3 months.
* Annex 15 n.º 4: the 30-day extension counts only if notified on or before day 30.
* Decree 16 n.º 2 b) sends the new decision deadline for mergers and demergers to annex art. 112.º, which only lists
  documents; the deadline (60 days) is in annex art. 111.º n.º 2, read from the DB and used here. Drafting slip, noted.
* Decree 16 n.º 4 "não referidos no n.º 1" must mean n.º 2 (n.º 1 is about communications); 16 n.º 10 gives "seis
  meses" without a starting point: read from entry into force. Decree 17 n.º 1 "notificam" (plural) for the CMVM alone.
* Decree 16 n.º 6 covers only firms "em atividade à data de publicação" (2021-12-10): a firm that started between
  publication and entry into force has no adaptation period (`art16_n6_window_gap`). Noted; such firms were authorised
  under the old regime during a seven-week window.
* Decree 19 n.º 1: "até ao termo do referido prazo" is read as up to the intended start date.
* Annex 10 n.º 2 (2 months) literally refers only to the consultations of n.º 1; n.º 4 extends "os números anteriores".
* A notice due some months or years before an act is counted back from the act
  (`Law.Prazos.mesesAntes`): the last day is the corresponding one, or the end of that month.

## Findings
* `art13_art14_conflict`: depends on the reading. By annex 13 n.º 1 the authorisation «caduca se
  esta não iniciar a sua atividade no prazo de 12 meses»; by annex 14 n.º 1 b) the CMVM revokes it
  if the firm «não tiver prestado quaisquer serviços de investimento ou exercido quaisquer
  atividades de investimento nos 6 meses precedentes».
  - 14 n.º 1 b) also covers the firm that never started: 6 to 12 months after the authorisation it
    is still within its start period under art. 13, but the authorisation must be revoked;
  - it covers only the firm that had started and stopped, art. 13 being the special rule for the one
    that has not started. No defect.

## Left out
Purely descriptive content (definitions of annex 7 other than the numeric tests, document lists of 37 n.º 2 and n.º 5,
the information duties of 37 n.º 6-7, 5 n.ºs 5-8, 6 n.ºs 3-4 and 6, 14 n.ºs 3-4, 20 n.ºs 3-5, 31 n.ºs 3 and 8, 10 n.º 5).
Annex 37 n.º 5 c) refers to "alínea g) do n.º 2 do artigo anterior", not read here.
-/

namespace Law.Acts.DL_109_H_2021.P019

open Law
open Law.Prazos (addMonths mesesAntes)

/-! ## Month arithmetic -/

theorem daysInMonth_le (y m : Nat) : Date.daysInMonth y m ≤ 31 := by
  unfold Date.daysInMonth; split <;> (try split) <;> omega

/-- Adding more months never gives an earlier date (CC 279 c) counting). -/
theorem addMonths_mono (t : Date) {j k : Nat} (h : j ≤ k) : addMonths t j ≤ addMonths t k := by
  show (addMonths t j).key ≤ (addMonths t k).key
  rcases Nat.lt_or_eq_of_le h with h | h
  · simp only [addMonths, Date.key]
    have h1 := daysInMonth_le (t.y + (t.m - 1 + j) / 12) ((t.m - 1 + j) % 12 + 1)
    have h2 : min t.d (Date.daysInMonth (t.y + (t.m - 1 + j) / 12) ((t.m - 1 + j) % 12 + 1)) ≤ 31 :=
      Nat.le_trans (Nat.min_le_right _ _) h1
    omega
  · subst h; exact Nat.le_refl _

/-! ## Decree dates -/

/-- Source: DL 109-H/2021 [decreto] art. 23 n.º 1 (vigor 1900-01-01). Entry into force: 1 February 2022. -/
def entradaEmVigor : Date := ⟨2022, 2, 1⟩

/-- Publication date, DR n.º 238/2021, 2.º Suplemento, Série I de 2021-12-10 (DB header of DL 109-H/2021). -/
def publicacao : Date := ⟨2021, 12, 10⟩

/-- Source: DL 109-H/2021 [decreto] art. 23 n.º 2 a) (vigor 1900-01-01). Arts. 18 and 19 enter into force on
28 February 2022. -/
def vigorArts18e19 : Date := ⟨2022, 2, 28⟩

/-! ## Annex art. 11 — decision deadline (used by 15, 16) -/

/-- Source: DL 109-H/2021 [anexo] art. 11 n.º 1-2 (vigor 1900-01-01). Decision notified within 2 months of the
request or of the complementary information, never later than 6 months after the initial request. -/
def art11Deadline (initial : Date) (complementary : Option Date) : Date :=
  let a := addMonths (complementary.getD initial) 2
  let cap := addMonths initial 6
  if a ≤ cap then a else cap

theorem art11_le_cap (i : Date) (c : Option Date) : art11Deadline i c ≤ addMonths i 6 := by
  unfold art11Deadline; dsimp only; split
  · assumption
  · exact Nat.le_refl _

/-- The 6-month cap bites: complementary information received 5 months in. -/
theorem art11_cap_binds :
    art11Deadline ⟨2024, 1, 15⟩ (some ⟨2024, 6, 15⟩) = ⟨2024, 7, 15⟩ := by decide

/-! ## Decree art. 16 — transitional rules -/

inductive Authority | cmvm | bancoDePortugal
  deriving DecidableEq, Repr

inductive PendingKind
  | constitution        -- n.º 2 a)
  | mergerDemerger      -- n.º 2 b)
  | other               -- n.º 4 (subsequent changes, qualifying holdings, fit and proper, statutes)
  deriving DecidableEq, Repr

/-- Source: DL 109-H/2021 [anexo] art. 111 n.º 2 (vigor 1900-01-01). CMVM decides merger, demerger and transformation
requests within 60 days of receiving all the elements. -/
def art111Days : Nat := 60

/-- Source: DL 109-H/2021 [decreto] art. 16 n.º 1, 4 e 5 (vigor 1900-01-01). Who handles a matter after entry into
force: CMVM for communications and pending procedures; BdP keeps the contraordenação proceedings it opened before. -/
def competent (isContraordenacaoOpenedByBdP : Bool) (openedOn : Date) : Authority :=
  if isContraordenacaoOpenedByBdP && decide (openedOn < entradaEmVigor) then .bancoDePortugal else .cmvm

/-- Source: DL 109-H/2021 [decreto] art. 16 n.º 2 a)-b) (vigor 1900-01-01). New decision deadline of a request pending at
the BdP: constitution requests become start-of-activity requests under annex 11 (counted from entry into force); merger
and demerger requests get the annex 111 n.º 2 60 days (the text cites art. 112.º). `none` for n.º 4 procedures
("regime aplicável"). -/
def art16PendingDeadline (k : PendingKind) (complementary : Option Date) : Option Date :=
  match k with
  | .constitution => some (art11Deadline entradaEmVigor complementary)
  | .mergerDemerger => some (entradaEmVigor.addDays art111Days)
  | .other => none

/-- Source: DL 109-H/2021 [decreto] art. 16 n.º 3 b) (vigor 1900-01-01). Halved annex 11 deadlines (1 month, cap 3
months) for entities already authorised by the BdP with no registration pending at the CMVM. -/
def art11HalvedDeadline (initial : Date) (complementary : Option Date) : Date :=
  let a := addMonths (complementary.getD initial) 1
  let cap := addMonths initial 3
  if a ≤ cap then a else cap

inductive Art16n3Outcome
  | convertedLikeN2a     -- a): pending CVM 295 registration converts
  | mustApplyHalved      -- b): files a start-of-activity request, halved deadlines
  deriving DecidableEq, Repr

/-- Source: DL 109-H/2021 [decreto] art. 16 n.º 3 a)-b) (vigor 1900-01-01). BdP-authorised constitution without CMVM
registration. -/
def art16n3 (registrationPendingAtCMVM : Bool) : Art16n3Outcome :=
  if registrationPendingAtCMVM then .convertedLikeN2a else .mustApplyHalved

/-- Halving never lengthens: the halved deadline is never later than the annex 11 one, when no complementary information
arrives. -/
theorem halved_le_normal (i : Date) : art11HalvedDeadline i none ≤ art11Deadline i none := by
  have h12 : addMonths i 1 ≤ addMonths i 2 := addMonths_mono i (by decide)
  have h13 : addMonths i 1 ≤ addMonths i 3 := addMonths_mono i (by decide)
  have h26 : addMonths i 2 ≤ addMonths i 6 := addMonths_mono i (by decide)
  have h36 : addMonths i 3 ≤ addMonths i 6 := addMonths_mono i (by decide)
  simp only [art11HalvedDeadline, art11Deadline, Option.getD]
  simp only [h13, h26, if_true]
  exact h12

/-- Source: DL 109-H/2021 [decreto] art. 16 n.º 6 (vigor 1900-01-01). Six months after entry into force to adapt
policies and statutes, only for firms active at the publication date. -/
def art16n6Deadline (activeSince : Date) : Option Date :=
  if activeSince ≤ publicacao then some (addMonths entradaEmVigor 6) else none

/-- Firms that started between publication and entry into force get no adaptation period. -/
theorem art16_n6_window_gap : art16n6Deadline ⟨2022, 1, 10⟩ = none ∧
    art16n6Deadline ⟨2021, 12, 10⟩ = some ⟨2022, 8, 1⟩ := by decide

/-- Source: DL 109-H/2021 [decreto] art. 16 n.º 7 (vigor 1900-01-01). Three months to change the firm name; the
annex 15 n.º 4 a) communication is dispensed when only the ending is replaced by «Empresa de Investimento». -/
def art16n7Deadline : Date := addMonths entradaEmVigor 3
/-- Source: DL 109-H/2021 [decreto] art. 16 n.º 7 (vigor 1900-01-01). Dispensation of the prior communication. -/
def art16n7CommunicationNeeded (onlyEndingReplacedByEI : Bool) : Bool := !onlyEndingReplacedByEI

/-- Source: DL 109-H/2021 [decreto] art. 16 n.º 10 (vigor 1900-01-01). Companies with «empresa de investimento» in the
name but no investment object: 6 months (read from entry into force) to change name and statutes. -/
def art16n10Deadline : Date := addMonths entradaEmVigor 6

inductive EmolumentGround | n6 | n7 | n10
  deriving DecidableEq, Repr

/-- Source: DL 109-H/2021 [decreto] art. 16 n.º 8 e 10 (vigor 1900-01-01). Name-admissibility and commercial-registry
acts done under these rules are free of emoluments during the respective period. -/
def emolumentExempt (g : EmolumentGround) (actDate : Date) : Bool :=
  decide (actDate ≤ match g with
    | .n6 => addMonths entradaEmVigor 6
    | .n7 => art16n7Deadline
    | .n10 => art16n10Deadline)

/-- A name change done in June 2022 is exempt as a statute adaptation (n.º 6) but not as a name change (n.º 7). -/
theorem emolument_ground_matters :
    emolumentExempt .n6 ⟨2022, 6, 15⟩ = true ∧ emolumentExempt .n7 ⟨2022, 6, 15⟩ = false := by decide

inductive Status | authorisedRGEI | notAuthorised
  deriving DecidableEq, Repr

/-- Source: DL 109-H/2021 [decreto] art. 16 n.º 9 (vigor 1900-01-01). CMVM registration as financial intermediary
converts automatically into an RGEI start-of-activity authorisation (with the registered activities). -/
def statusAtEntry (registeredAsIntermediary : Bool) : Status :=
  if registeredAsIntermediary then .authorisedRGEI else .notAuthorised

/-! ## Decree art. 17 — large investment firms -/

/-- Source: DL 109-H/2021 [decreto] art. 17 n.º 1 (vigor 1900-01-01). 30 thousand million euros, in cents. -/
def thirtyBn : Cents := 3000000000000

/-- Source: DL 109-H/2021 [decreto] art. 17 n.º 1 (vigor 1900-01-01). CMVM informs the BdP (and the applicant is
notified) when an application filed before 25 Dec 2019 for the RGICSF 1.º-A n.º 2 activities projects total assets
≥ 30 thousand million euros. -/
def art17InformBdP (appliedOn : Date) (rgicsfActivities : Bool) (projectedAssets : Cents) : Bool :=
  decide (appliedOn < ⟨2019, 12, 25⟩) && rgicsfActivities && decide (projectedAssets ≥ thirtyBn)

/-- Source: DL 109-H/2021 [decreto] art. 17 n.º 2 (vigor 1900-01-01). Firms authorised and active on 24 Dec 2019 apply
as credit institution within 30 days of entry into force. -/
def art17ApplicationDeadline (activeOn20191224 rgicsfActivities : Bool) : Option Date :=
  if activeOn20191224 && rgicsfActivities then some (entradaEmVigor.addDays 30) else none

/-- Source: DL 109-H/2021 [decreto] art. 17 n.º 3 (vigor 1900-01-01). BdP takes over the procedure from its
notification, if it decides the firm must be authorised as credit institution. -/
def art17Responsible (bdpNotifiedOn : Option Date) (today : Date) : Authority :=
  match bdpNotifiedOn with
  | some d => if d ≤ today then .bancoDePortugal else .cmvm
  | none => .cmvm

/-- The two cut-offs of art. 17 meet without gap or overlap: an application of 24 Dec 2019 is in n.º 1, one of
25 Dec is not. -/
theorem art17_cutoff : art17InformBdP ⟨2019, 12, 24⟩ true thirtyBn = true ∧
    art17InformBdP ⟨2019, 12, 25⟩ true thirtyBn = false := by decide

/-! ## Decree art. 18 — suspension of execution-quality reports -/

/-- Source: DL 109-H/2021 [decreto] art. 18 (vigor 1900-01-01). Duty of CVM 330 n.ºs 14-16 suspended from entry into
force of art. 18 (28 Feb 2022) until 28 Feb 2023. -/
def reportingSuspended (d : Date) : Bool := decide (vigorArts18e19 ≤ d) && decide (d ≤ ⟨2023, 2, 28⟩)

/-- The suspension is spent at the DB snapshot. -/
theorem art18_spent : reportingSuspended snapshot = false := by decide

/-! ## Decree art. 19 — switch to electronic information -/

inductive Medium | paper | electronic
  deriving DecidableEq, Repr

/-- Source: DL 109-H/2021 [decreto] art. 19 n.º 1 (vigor 1900-01-01). Minimum notice of eight weeks, in days. -/
def art19NoticeDays : Nat := 8 * 7

/-- Source: DL 109-H/2021 [decreto] art. 19 n.º 1-3 (vigor 1900-01-01). Medium of a retail client from the intended
start date: clients already electronic are outside the rule (n.º 3); paper clients move to electronic only if notified
at least 8 weeks before and they did not ask for paper by the start date. -/
def mediumFrom (paperNow : Bool) (noticeOn start : Date) (paperRequestOn : Option Date) : Medium :=
  if !paperNow then .electronic
  else if noticeOn.addDays art19NoticeDays ≤ start &&
      (match paperRequestOn with | some r => !decide (r ≤ start) | none => true) then .electronic
  else .paper

/-- A notice of 55 days keeps the client on paper whatever the client does. -/
theorem art19_short_notice : mediumFrom true ⟨2022, 3, 1⟩ ⟨2022, 4, 25⟩ none = .paper ∧
    mediumFrom true ⟨2022, 3, 1⟩ ⟨2022, 4, 26⟩ none = .electronic := by decide

/-! ## Annex art. 3 — initial capital -/

structure Services where
  dealingOwnAccount : Bool
  underwritingFirmCommitment : Bool   -- tomada firme e/ou colocação com garantia
  operatesOTF : Bool                  -- gestão de sistemas organizados de negociação
  rto : Bool                          -- receção e transmissão de ordens
  execution : Bool
  portfolioMgmt : Bool
  advice : Bool
  placingNoCommitment : Bool
  otherService : Bool                 -- any service not named in a) or b)
  holdsClientAssets : Bool            -- autorizada a deter fundos ou valores de clientes
  deriving DecidableEq, Repr

/-- Source: DL 109-H/2021 [anexo] art. 3 n.º 1 a)-c) (vigor 1900-01-01). Floors in cents. -/
def floorA : Cents := 75000000
def floorB : Cents := 7500000
def floorC : Cents := 15000000

/-- Source: DL 109-H/2021 [anexo] art. 3 n.º 1 a) (vigor 1900-01-01). Enumerative reading. -/
def appliesA (s : Services) : Bool :=
  s.dealingOwnAccount || s.underwritingFirmCommitment || (s.dealingOwnAccount && s.operatesOTF)

def bServices (s : Services) : Bool :=
  s.rto || s.execution || s.portfolioMgmt || s.advice || s.placingNoCommitment

/-- Source: DL 109-H/2021 [anexo] art. 3 n.º 1 b) (vigor 1900-01-01). Any of the five services, no client assets. -/
def appliesB (s : Services) : Bool := bServices s && !s.holdsClientAssets

inductive CReading | perActivity | perSituation
  deriving DecidableEq, Repr

/-- Source: DL 109-H/2021 [anexo] art. 3 n.º 1 c) (vigor 1900-01-01). Activities not referred to in a) or b); per
situation, also b)-services offered while holding client assets. -/
def appliesC (r : CReading) (s : Services) : Bool :=
  s.otherService || (s.operatesOTF && !s.dealingOwnAccount) ||
    (r == .perSituation && bServices s && s.holdsClientAssets)

/-- Source: DL 109-H/2021 [anexo] art. 3 n.º 1 (vigor 1900-01-01). Minimum initial share capital: the highest floor of
the applicable alíneas; `none` if none applies. -/
def minCapital (r : CReading) (s : Services) : Option Cents :=
  if appliesA s then some floorA
  else if appliesC r s then some floorC
  else if appliesB s then some floorB
  else none

/-- Literal cumulative reading of a) ("negociação por conta própria e tomada firme"). -/
def appliesACumulative (s : Services) : Bool :=
  (s.dealingOwnAccount && s.underwritingFirmCommitment) || (s.dealingOwnAccount && s.operatesOTF)

theorem otf_clause_redundant (s : Services) :
    appliesA s = (s.dealingOwnAccount || s.underwritingFirmCommitment) := by
  cases s; rename_i a b c _ _ _ _ _ _ _; cases a <;> cases b <;> cases c <;> rfl

def pureDealer : Services := ⟨true, false, false, false, false, false, false, false, false, true⟩

theorem art3_readings_differ : appliesA pureDealer = true ∧ appliesACumulative pureDealer = false ∧
    appliesC .perSituation pureDealer = false := by decide

def adviserHoldingAssets : Services := ⟨false, false, false, false, false, false, true, false, false, true⟩

theorem art3_activity_reading_gap : minCapital .perActivity adviserHoldingAssets = none ∧
    minCapital .perSituation adviserHoldingAssets = some floorC := by decide

/-- Under the per-situation reading every firm offering some service has a floor, and it is one of the three. -/
theorem minCapital_total (s : Services)
    (h : appliesA s || bServices s || s.otherService || s.operatesOTF) :
    minCapital .perSituation s = some floorA ∨ minCapital .perSituation s = some floorB ∨
      minCapital .perSituation s = some floorC := by
  cases s; rename_i a b c d e f g p o k
  cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> cases f <;> cases g <;> cases p <;> cases o <;>
    cases k <;> simp_all [minCapital, appliesA, appliesB, appliesC, bServices]

theorem floors_ordered : floorB < floorC ∧ floorC < floorA := by decide

/-! ## Annex arts. 5 and 6 — application of the credit-institution prudential regime -/

/-- Source: DL 109-H/2021 [anexo] art. 5 n.º 2 a)-c) (vigor 1900-01-01). 15 thousand million euros, in cents. -/
def fifteenBn : Cents := 1500000000000
/-- Source: DL 109-H/2021 [anexo] art. 6 n.º 1 (vigor 1900-01-01). 5 thousand million euros, in cents. -/
def fiveBn : Cents := 500000000000

structure Member where
  assetsAvg12 : Cents          -- average of the 12 preceding months
  dealerOrUnderwriter : Bool
  nonEUSubsidiary : Bool
  deriving DecidableEq, Repr

def counted (m : Member) : Bool :=
  m.dealerOrUnderwriter && !m.nonEUSubsidiary && decide (m.assetsAvg12 < fifteenBn)

/-- Source: DL 109-H/2021 [anexo] art. 5 n.º 2 b) (vigor 1900-01-01). Sum of the members individually below 15 thousand
million that deal on own account or underwrite, excluding non-EU subsidiaries. -/
def groupSmallSum (g : List Member) : Cents :=
  ((g.filter counted).map (·.assetsAvg12)).foldr (· + ·) 0

structure Art6Input where
  dealerOrUnderwriter : Bool
  excludedType : Bool            -- n.º 2: commodity dealers, CIUs, insurers
  assetsAvg12 : Cents            -- consolidated, 12 consecutive months
  systemicRisk : Bool            -- a)
  clearingMember : Bool          -- b)
  cmvmJustified : Bool           -- c) judgment
  deriving DecidableEq, Repr

/-- Source: DL 109-H/2021 [anexo] art. 6 n.º 1-2 (vigor 1900-01-01). CMVM may subject the firm to the
credit-institution requirements. -/
def art6Eligible (i : Art6Input) : Bool :=
  i.dealerOrUnderwriter && !i.excludedType && decide (i.assetsAvg12 ≥ fiveBn) &&
    (i.systemicRisk || i.clearingMember || i.cmvmJustified)

/-- Source: DL 109-H/2021 [anexo] art. 6 n.º 5 (vigor 1900-01-01). The decision lapses if the threshold is no longer met
over 12 consecutive months. -/
def art6Lapses (assetsAvg12 : Cents) : Bool := decide (assetsAvg12 < fiveBn)

/-- Source: DL 109-H/2021 [anexo] art. 5 n.º 2 a)-c) (vigor 1900-01-01). Titles II and III ch. I-III do not apply. -/
def art5n2 (dealerOrUnderwriter excludedType : Bool) (ownAvg12 : Cents) (group : List Member)
    (art6Decision : Bool) : Bool :=
  dealerOrUnderwriter && !excludedType &&
    (decide (ownAvg12 ≥ fifteenBn) ||
     (decide (ownAvg12 < fifteenBn) && decide (groupSmallSum group ≥ fifteenBn)) ||
     (art6Decision && decide (ownAvg12 ≥ fiveBn)))

/-- Source: DL 109-H/2021 [anexo] art. 5 n.º 3 a) (vigor 1900-01-01). CMVM informs within 2 months of the
notification. -/
def art5InformDeadline (notificationReceived : Date) : Date := addMonths notificationReceived 2

/-- A group consisting of a single counted member never reaches the b) sum. -/
theorem art5_group_single_member (m : Member) : groupSmallSum [m] < fifteenBn := by
  cases m with
  | mk a d n =>
    unfold groupSmallSum counted
    cases d <;> cases n <;> by_cases h : a < fifteenBn <;> simp [List.filter, h] <;> decide

/-- The 5 thousand million test of art. 5 n.º 2 c) adds nothing to a lawful art. 6 decision. -/
theorem art5_c_threshold_redundant (i : Art6Input) (h : art6Eligible i = true) (g : List Member) :
    art5n2 i.dealerOrUnderwriter i.excludedType i.assetsAvg12 g true = true := by
  simp only [art6Eligible, Bool.and_eq_true, decide_eq_true_eq] at h
  simp [art5n2, h.1.1.1, h.1.1.2, h.1.2]

theorem art6_eligible_not_lapsed (i : Art6Input) (h : art6Eligible i = true) :
    art6Lapses i.assetsAvg12 = false := by
  simp only [art6Eligible, Bool.and_eq_true, decide_eq_true_eq] at h
  simp only [art6Lapses, decide_eq_false_iff_not]; exact Int.not_lt.mpr h.1.2

/-! ## Annex art. 7 — numeric definitional tests -/

/-- Source: DL 109-H/2021 [anexo] art. 7 n.º 1 a) (vigor 1900-01-01). Subsidiaries are "principalmente" credit
institutions, investment firms or financial institutions if at least one is a CI or IF and more than 50 % of some
indicator (equity, assets, revenue, staff, other) is attached to them. Shares in milli-percent. -/
def principallyFinancial (someCIorIF : Bool) (indicatorShares : List Rate) : Bool :=
  someCIorIF && indicatorShares.any (fun r => decide (r > 50000))

/-- Source: DL 109-H/2021 [anexo] art. 7 n.º 1 v) (vigor 1900-01-01). Participação qualificada: 10 % or more of capital
or votes, or significant influence. -/
def qualifyingHolding (capital votes : Rate) (significantInfluence : Bool) : Bool :=
  decide (capital ≥ 10000) || decide (votes ≥ 10000) || significantInfluence

/-- Source: DL 109-H/2021 [anexo] art. 7 n.º 1 w) (vigor 1900-01-01). Relação estreita: 20 % or more of votes or
capital, or a control relationship. -/
def closeLink (capital votes : Rate) (control : Bool) : Bool :=
  decide (capital ≥ 20000) || decide (votes ≥ 20000) || control

theorem closeLink_holding_qualifies (c v : Int) (h : closeLink c v false = true) :
    qualifyingHolding c v false = true := by
  simp only [closeLink, qualifyingHolding, Bool.or_false, Bool.or_eq_true, decide_eq_true_eq] at *
  rcases h with h | h
  · exact Or.inl (Int.le_trans (by decide) h)
  · exact Or.inr (Int.le_trans (by decide) h)

theorem half_is_not_principal : principallyFinancial true [50000] = false := by decide

/-! ## Annex art. 10 — prior consultation -/

structure Applicant where
  subsidiaryOfBdPSupervisedCI : Bool        -- n.º 1 a), incl. subsidiary of its parent
  subsidiaryOfASFSupervisedInsurer : Bool   -- n.º 1 b)
  linkedToOtherMSFirmOrCIOrOperator : Bool  -- n.º 3 and 4 a)
  linkedToOtherMSInsurer : Bool             -- n.º 4 b)
  deriving DecidableEq, Repr

/-- Source: DL 109-H/2021 [anexo] art. 10 n.º 1, 3 e 4 (vigor 1900-01-01). Authorities to consult before granting:
(BdP, ASF, other Member State supervisor). -/
def consultations (a : Applicant) : Bool × Bool × Bool :=
  (a.subsidiaryOfBdPSupervisedCI, a.subsidiaryOfASFSupervisedInsurer,
   a.linkedToOtherMSFirmOrCIOrOperator || a.linkedToOtherMSInsurer)

/-- Source: DL 109-H/2021 [anexo] art. 10 n.º 2 (vigor 1900-01-01). The consulted authority answers within 2 months. -/
def consultationReplyDeadline (requested : Date) : Date := addMonths requested 2

/-! ## Annex arts. 13 and 14 — lapse and revocation -/

/-- Source: DL 109-H/2021 [anexo] art. 13 n.º 1-2 (vigor 1900-01-01). Last day to start activity: 12 months from the
grant, plus an extension of at most 6 months granted on a reasoned request. -/
def startDeadline (grant : Date) (extensionMonths : Nat) : Date := addMonths grant (12 + min extensionMonths 6)

/-- Source: DL 109-H/2021 [anexo] art. 13 n.º 1-2 (vigor 1900-01-01). Lapse: activity not started
by the last day of the period, extension included, once that day has passed. -/
def lapsesAt (grant today : Date) (extensionMonths : Nat) (started : Option Date) : Bool :=
  Law.Prazos.emFalta (Law.Prazos.passaFim (startDeadline grant extensionMonths)) today started

/-- Before any transfer of the last day, the period ends between 12 and 18 months after the grant,
whatever extension is asked. -/
theorem startDeadline_bounds (grant : Date) (e : Nat) :
    addMonths grant 12 ≤ startDeadline grant e ∧ startDeadline grant e ≤ addMonths grant 18 :=
  ⟨addMonths_mono grant (by omega), addMonths_mono grant (by omega)⟩

/-- Granted on 10 March 2025: on 10 March 2026 it has not lapsed, the next day it has. -/
example : [10, 11].map (fun d => lapsesAt ⟨2025, 3, 10⟩ ⟨2026, 3, d⟩ 0 none) =
    [false, true] := by
  decide +kernel

structure RevocationFacts where
  expressRenunciation : Bool
  voluntaryDissolution : Bool
  monthsWithoutService : Nat        -- b)
  badInformation : Bool             -- c)
  conditionsNoLongerMet : Bool      -- d)
  seriousIrregularities : Bool      -- e)
  cannotHonourCommitments : Bool    -- f)
  prudentialBreach : Bool           -- g)
  seriousOrRepeatedBreach : Bool    -- h)
  investorOrMarketInterest : Bool   -- i)
  deriving DecidableEq, Repr

/-- Source: DL 109-H/2021 [anexo] art. 14 n.º 1 a)-i) (vigor 1900-01-01). The CMVM must revoke ("revoga"). -/
def mustRevoke (f : RevocationFacts) : Bool :=
  (f.expressRenunciation && !f.voluntaryDissolution) || decide (f.monthsWithoutService ≥ 6) ||
    f.badInformation || f.conditionsNoLongerMet || f.seriousIrregularities || f.cannotHonourCommitments ||
    f.prudentialBreach || f.seriousOrRepeatedBreach || f.investorOrMarketInterest

/-- Source: DL 109-H/2021 [anexo] art. 14 n.º 2 (vigor 1900-01-01). Prior consultation of the resolution authority for
firms dealing on own account or underwriting. -/
def revocationNeedsResolutionConsult (dealerOrUnderwriter : Bool) : Bool := dealerOrUnderwriter

def onlyIdle (m : Nat) : RevocationFacts :=
  ⟨false, false, m, false, false, false, false, false, false, false⟩

/-- Finding that depends on the reading: if annex 14 n.º 1 b) covers the firm that never started,
one that has not started, idle for `m` ≥ 6 months and still inside its art. 13 period (even without
extension), has not lapsed but the CMVM must revoke. No defect if it covers only the firm that
started and stopped. -/
theorem art13_art14_conflict (grant today : Date) (m : Nat) (h1 : 6 ≤ m)
    (h2 : ¬ Law.Prazos.passaFim (startDeadline grant 0) < today) :
    lapsesAt grant today 0 none = false ∧ mustRevoke (onlyIdle m) = true := by
  simp [lapsesAt, Law.Prazos.emFalta, h2, mustRevoke, onlyIdle]
  omega

/-! ## Annex art. 15 — change of scope -/

/-- Source: DL 109-H/2021 [anexo] art. 15 n.º 2-3 (vigor 1900-01-01). Decision on an expansion request within 2 months
of the complete request (art. 11 cap also applies). -/
def expansionDeadline (initial complete : Date) : Date :=
  let a := addMonths complete 2
  let b := art11Deadline initial (some complete)
  if a ≤ b then a else b

/-- Source: DL 109-H/2021 [anexo] art. 15 n.º 4 b)-c) (vigor 1900-01-01). The extension of 30 days is effective only if
notified before the initial 30 days end. -/
def oppositionPeriod (extensionNotifiedOnDay : Option Nat) : Nat :=
  match extensionNotifiedOnDay with
  | some d => if d ≤ 30 then 60 else 30
  | none => 30

/-- Source: DL 109-H/2021 [anexo] art. 15 n.º 4 d) (vigor 1900-01-01). Notified substantial changes may be made on day
`day` (counted from receipt of the notification) if the CMVM has not opposed. -/
def mayImplementChange (day : Nat) (opposed : Bool) (extensionNotifiedOnDay : Option Nat) : Bool :=
  !opposed && decide (day > oppositionPeriod extensionNotifiedOnDay)

theorem art15_max_wait (day : Nat) (e : Option Nat) (h : day > 60) : mayImplementChange day false e = true := by
  unfold mayImplementChange oppositionPeriod
  cases e with
  | none => simp; omega
  | some d => by_cases hd : d ≤ 30 <;> simp [hd] <;> omega

/-! ## Annex arts. 19, 20, 22, 24 — passport out -/

structure BranchNotice where
  memberState : Bool          -- a)
  programme : Bool            -- b)
  organisation : Bool         -- c)
  agentsInfo : Bool           -- d)
  agentNoBranchInHost : Bool  -- condition of e)
  agentProgramme : Bool       -- e)
  documentsAddress : Bool     -- f)
  deriving DecidableEq, Repr

/-- Source: DL 109-H/2021 [anexo] art. 19 n.º 1 a)-f) (vigor 1900-01-01). Complete branch notification. -/
def branchNoticeComplete (n : BranchNotice) : Bool :=
  n.memberState && n.programme && n.organisation && n.agentsInfo &&
    (!n.agentNoBranchInHost || n.agentProgramme) && n.documentsAddress

/-- Source: DL 109-H/2021 [anexo] art. 19 n.º 2 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279
c) (vigor 1900-01-01), counted back. Applies to services by art. 24 n.º 4. Changes communicated in
writing at least one month before implementation. -/
def changeNoticeOk (communicated implemented : Date) : Bool :=
  decide (communicated ≤ mesesAntes implemented 1)

/-- Notice on 31 January for 28 February: the last day was 28 January. -/
example : changeNoticeOk ⟨2027, 1, 31⟩ ⟨2027, 2, 28⟩ = false := by decide

/-- Source: DL 109-H/2021 [anexo] art. 20 n.º 1-2 (vigor 1900-01-01). CMVM forwards the branch notification within 3
months, only if it is favourable; `none` otherwise. -/
def branchForwardDeadline (received : Date) (favourable : Bool) : Option Date :=
  if favourable then some (addMonths received 3) else none

/-- Source: DL 109-H/2021 [anexo] art. 22 (vigor 1900-01-01). Branch may be established on the host communication or,
failing it, two months after the CMVM transmission. -/
def branchMayStart (transmitted : Date) (hostCommunication : Option Date) : Date :=
  let silence := addMonths transmitted 2
  match hostCommunication with
  | some d => if d ≤ silence then d else silence
  | none => silence

theorem branchMayStart_le (t : Date) (h : Option Date) : branchMayStart t h ≤ addMonths t 2 := by
  unfold branchMayStart
  cases h with
  | none => exact Nat.le_refl _
  | some d => simp only; split
              · assumption
              · exact Nat.le_refl _

/-- Source: DL 109-H/2021 [anexo] art. 24 n.º 2 (vigor 1900-01-01). Services notification: elements a), b), d) of
art. 19 n.º 1. -/
def servicesNoticeComplete (n : BranchNotice) : Bool := n.memberState && n.programme && n.agentsInfo

/-- Source: DL 109-H/2021 [anexo] art. 24 n.º 3 (vigor 1900-01-01). CMVM forwards within one month. -/
def servicesForwardDeadline (received : Date) : Date := addMonths received 1

theorem services_faster_than_branch (r : Date) :
    servicesForwardDeadline r ≤ addMonths r 3 := addMonths_mono r (by decide)

/-! ## Annex art. 31 — incoming EU branch -/

/-- Source: DL 109-H/2021 [anexo] art. 31 n.º 4-5 (vigor 1900-01-01). The branch may be established once the CMVM
communicates, or after 2 months of silence from the home-supervisor communication. -/
def incomingMayEstablish (homeCommunication : Date) (cmvmAnswer : Option Date) (today : Date) : Bool :=
  (match cmvmAnswer with | some d => decide (d ≤ today) | none => false) ||
    decide (addMonths homeCommunication 2 < today)

/-- Source: DL 109-H/2021 [anexo] art. 31 n.º 5 (vigor 1900-01-01). Activity also requires registration. -/
def incomingMayOperate (homeCommunication : Date) (cmvmAnswer : Option Date) (today : Date) (registered : Bool) :
    Bool :=
  incomingMayEstablish homeCommunication cmvmAnswer today && registered

/-- Source: DL 109-H/2021 [anexo] art. 31 n.º 6-7 (vigor 1900-01-01). Changes (and new establishments' addresses)
communicated 30 days in advance. -/
def incomingChangeNoticeOk (communicated change : Date) : Bool := decide (communicated.addDays 30 ≤ change)

/-! ## Annex art. 37 — third-country branch -/

/-- Source: DL 109-H/2021 [anexo] art. 37 n.º 4 (vigor 1900-01-01). Decision within six months. -/
def thirdCountryDecisionDeadline (received : Date) : Date := addMonths received 6

/-- Source: DL 109-H/2021 [anexo] art. 37 n.º 5 (vigor 1900-01-01). Annual information in the first semester. -/
def annualReportOnTime (year : Nat) (sent : Date) : Bool := sent.y == year && decide (sent.m ≤ 6)

/-- Source: DL 109-H/2021 [anexo] art. 37 n.º 1 (vigor 1900-01-01). Art. 13 applies to the third-country branch: same
start deadline as a domestic firm. -/
def thirdCountryStartDeadline (grant : Date) (extensionMonths : Nat) : Date := startDeadline grant extensionMonths

/-- A domestic applicant's annex 11 deadline is never later than the flat six months of a third-country branch. -/
theorem domestic_not_slower (r : Date) (c : Option Date) :
    art11Deadline r c ≤ thirdCountryDecisionDeadline r := art11_le_cap r c

end Law.Acts.DL_109_H_2021.P019
