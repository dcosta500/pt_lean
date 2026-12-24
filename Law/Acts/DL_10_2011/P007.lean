import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Auxiliares

/-!
# Regime Jurídico da Arbitragem em Matéria Tributária (DL 10/2011): arbitrators, request, constitution, decision

## Articles formalized
DL 10/2011 [corpo] art. 7 (requirements for arbitrators), 8 (impediments), 10 (request: deadlines, content,
forwarding, presumed notification), 11 (designation procedure and constitution of the tribunal), 13 (effects of the
request: AT's 30-day window, lock on new acts, preclusion, effects of a judicial challenge), 17 (AT's answer, copy of
the administrative file, notice to the Ministério Público), 21 (six-month time limit and extensions), 22 (majority,
signatures, costs), 27 (challenge before the Tribunal Central Administrativo), 30 (transitional one-year option).

## Modelling choices and readings
* Days are `Date.toDays` numbers, as in `Law.Prazos.Counting`. Art. 3-A (same act, outside this batch, read from the
  DB) sends periods of the *procedimento* to the CPA and periods of the *processo* to the CPC; we use `cpaEnd` for the
  periods of art. 10 n.º 3, 11 and 13 (`procEnd`) and `cpcEnd` for art. 17 n.º 1 (`actEnd`).
* Art. 10 n.º 1: the 90 or 30 days come before the request that opens the *procedimento*, so art.
  3-A n.º 1 does not reach them. They are continuous and their end passes from a weekend or holiday
  (CPPT, art. 20 n.º 1, by art. 29 n.º 1 a)); the request goes to the CAAD, and not to a court, so
  the judicial holidays do not count. Two other readings: working days (art. 3-A n.º 1, as the
  article is in the chapter on the *procedimento*); or an act in court, whose end also passes from
  the judicial holidays, since the request has the effects of an impugnação (art. 13 n.º 5).
* Art. 27 n.º 1: the challenge is an act in court, so the end of the 15 days passes from a Sunday, a
  holiday or the judicial holidays (Código Civil, arts. 279 e) and 296). Two other readings: the
  application may be filed during the judicial holidays, so they are not equated to Sundays; or it
  is a period of the process and follows the Código de Processo Civil (art. 3-A n.º 2), which
  suspends it during them.
* Art. 27 n.º 1: the "15 dias" are kept as 15 days, because the text gives a number. The other
  reading: they are the two weeks of Código Civil, art. 279 d).
* Judgment criteria (capacity, moral standing, sense of public interest, "conhecimento especializado", the CPA art. 44
  n.º 1 impediments, "possa razoavelmente suspeitar-se") are `Bool` inputs.
* Art. 7 n.º 3: an Economics/Management graduate needs the 10 years of experience of n.º 2 "com as necessárias
  adaptações" (experience in the tax field, without being a jurist).
* Art. 8 n.º 1, "nos dois anos anteriores ao da sua indicação": main reading counts two years back from the day of
  indication (`windowStart`); `impedimento_leituras` shows that a calendar-year reading (the two years before the year
  of indication, plus that year) gives a different answer on concrete dates. Note, not a finding.
* Art. 11 n.º 1 c) with 13 n.º 1: when the AT notifies a decision under 13 n.º 1, the 10-day period runs from that
  notice; if both notices exist we take the later one (the count cannot start before the parties know who the
  arbitrators are). Opposition by a party stops the constitution (`none`).
* Art. 11 n.º 4: a late indication by the AT is disregarded and the Conselho Deontológico designates.
* Art. 11 n.º 7: constitution 10 days after the communication of the third arbitrator, "desde que decorrido" the 30-day
  period of 13 n.º 1: modelled as the later of the two (`constituicao_apos_janela`).
* Art. 21: the extensions are counted from the start date (6 + 2k months); `prorrogacao_encadeada_difere` shows that
  chaining each two-month extension on the previous end gives a different (earlier) day.
* Art. 30: the date of entry into force is not in the DB text of this act, so it is a parameter. The one-year window
  has long expired; the rule is formalized anyway because it has a trigger and a deadline.

## Notes (not findings)
* Art. 10 n.º 1 b) refers to "alíneas b) e c) do artigo 2.º"; art. 2 n.º 1 c) is "(Revogada)". The reference to c)
  is dead and changes nothing.
* Art. 11 n.º 5 counts five days "a contar da receção da notificação referida no n.º 3", but n.º 3 mentions no
  notification (the AT "indica" its arbitrator); read as the receipt of that indication.
* Art. 11 n.º 7 sets no period for the president to communicate the third arbitrator, and art. 6 n.º 2 b) sets none
  for the Conselho Deontológico when the arbitrators do not agree: the timeline of the collective case has no overall
  bound. The periods that exist are encoded.
* Art. 22 n.º 3 (signature by all arbitrators) and n.º 5 (dissenting vote) are compatible: a dissenter still signs.

## Findings
None.

## Left out
Art. 7 n.º 5 (lists drawn up under the Estatutos and Regulamento of the CAAD), art. 17 n.º 2 consequence of CPPT
110 n.º 5 and art. 22 n.º 2 (CPPT 123, reference only), art. 27 n.º 2 (CPTA appeal regime by reference).
-/

namespace Law.Acts.DL_10_2011.P007

open Law Law.Prazos

/-! ## Counting (art. 3-A, outside the batch) -/

/-- Source: DL 10/2011 [corpo] art. 3-A n.º 1 (vigor 2013-01-01). Periods of the arbitral *procedimento* count under
the CPA (business days, start day excluded). -/
def procEnd (C : Cal) (s n : Nat) : Nat := cpaEnd C false s n

/-- Source: DL 10/2011 [corpo] art. 3-A n.º 2 (vigor 2013-01-01). Periods for acts in the arbitral *processo* count
under the CPC (continuous, suspended in judicial holidays for periods under six months). -/
def actEnd (C : Cal) (s n : Nat) : Nat := cpcEnd C false s n

/-! ## Art. 7 — requirements for arbitrators -/

/-- Profile of a candidate arbitrator. -/
structure Candidate where
  /-- n.º 1: "comprovada capacidade técnica, idoneidade moral e sentido de interesse público" (judgment). -/
  capacity : Bool
  idoneity : Bool
  publicInterest : Bool
  /-- n.º 2: is a jurist. -/
  jurist : Bool
  /-- n.º 3: graduate in Economics or Management. -/
  econOrMgmt : Bool
  /-- n.ºs 2–3: years of proven professional experience in tax law (or, for n.º 3, in the tax field). -/
  taxYears : Nat
  /-- n.º 4: has exercised public functions of magistracy. -/
  exMagistrate : Bool
  /-- n.º 4: doctorate in legal-economic sciences. -/
  doctorate : Bool
  /-- n.º 4: in the last two years provided professional services to any party in a tax arbitration. -/
  servedPartyLast2y : Bool
  /-- n.º 7: retired (jubilado) magistrate, and whether he declared renunciation of that status. -/
  jubilado : Bool
  renounced : Bool
  deriving Repr

/-- Source: DL 10/2011 [corpo] art. 7 n.ºs 1, 2, 7 (vigor 2021-02-27). General requirements: n.º 1 qualities, jurist
with at least 10 years of tax-law experience, and a retired magistrate must renounce that status. -/
def generalOk (c : Candidate) : Bool :=
  c.capacity && c.idoneity && c.publicInterest && (!c.jubilado || c.renounced)

def juristOk (c : Candidate) : Bool := generalOk c && c.jurist && 10 ≤ c.taxYears

/-- Source: DL 10/2011 [corpo] art. 7 n.º 3 (vigor 2021-02-27). An Economics/Management graduate may be a
*non-president* arbitrator, only in questions needing specialised knowledge of other areas, n.ºs 1–2 applying with
adaptations (10 years in the tax field). -/
def economistOk (c : Candidate) (specialised : Bool) : Bool :=
  generalOk c && specialised && c.econOrMgmt && 10 ≤ c.taxYears

/-- Role in the tribunal. -/
inductive Role | singular | adjunto | presidenteColetivo
  deriving DecidableEq, Repr

/-- Source: DL 10/2011 [corpo] art. 7 n.ºs 1–4 (vigor 2021-02-27). Eligibility for a role. The president of a
collective tribunal must also be an ex-magistrate or hold a doctorate in legal-economic sciences, and must not have
served any party in a tax arbitration in the last two years. A singular arbitrator presides, so n.º 3 does not
reach him. -/
def eligible (c : Candidate) (r : Role) (specialised : Bool) : Bool :=
  match r with
  | .singular => juristOk c
  | .adjunto => juristOk c || economistOk c specialised
  | .presidenteColetivo =>
      juristOk c && (c.exMagistrate || c.doctorate) && !c.servedPartyLast2y

/-- Who designates (art. 6, read from the DB: n.º 1 / n.º 2 a) Conselho Deontológico, n.º 2 b) the parties). -/
inductive Designator | conselho | partes
  deriving DecidableEq, Repr

/-- Source: DL 10/2011 [corpo] art. 7 n.º 6 (vigor 2021-02-27). Arbitrators on the presidents' list cannot be
designated by the parties. -/
def designationAllowed (onPresidentList : Bool) (d : Designator) : Bool :=
  !(onPresidentList && d == .partes)

/-- A candidate who is not a jurist can never preside a collective tribunal nor sit alone, whatever his experience. -/
theorem nao_jurista_nunca_preside (c : Candidate) (s : Bool) (h : c.jurist = false) :
    eligible c .presidenteColetivo s = false ∧ eligible c .singular s = false := by
  simp [eligible, juristOk, h]

/-- An Economics/Management graduate who is not a jurist is an eligible adjunto only in specialised questions. -/
theorem economista_so_especializado (c : Candidate) (h : c.jurist = false) :
    eligible c .adjunto false = false := by
  simp [eligible, juristOk, economistOk, h]

/-! ## Art. 8 — impediments -/

/-- A past relationship of the designated person (n.º 1 a) or b)), as an interval of days. -/
structure Relation where
  fromDay : Date
  toDay : Date

/-- Start of the look-back window: two years before the day of indication (CC 279 c) style). -/
def windowStart (ind : Date) : Date := ⟨ind.y - 2, ind.m, min ind.d (Date.daysInMonth (ind.y - 2) ind.m)⟩

/-- Source: DL 10/2011 [corpo] art. 8 n.º 1 (vigor 1900-01-01). Impediment: a CPA art. 44 n.º 1 case, or a
relationship of type a) or b) that existed during the two years before the indication (day reading). -/
def impeded (cpa44 : Bool) (rels : List Relation) (ind : Date) : Bool :=
  cpa44 || rels.any (fun r => decide (windowStart ind ≤ r.toDay) && decide (r.fromDay ≤ ind))

/-- Calendar-year reading of "nos dois anos anteriores ao [ano] da sua indicação", including the year itself. -/
def impededYears (cpa44 : Bool) (rels : List Relation) (ind : Date) : Bool :=
  cpa44 || rels.any (fun r => decide (ind.y - 2 ≤ r.toDay.y) && decide (r.fromDay ≤ ind))

/-- The two readings of the window differ: a relationship that ended on 2 January 2024 impedes an indication on
15 December 2026 under the calendar-year reading but not under the day reading. -/
theorem impedimento_leituras :
    impeded false [⟨⟨2020, 1, 1⟩, ⟨2024, 1, 2⟩⟩] ⟨2026, 12, 15⟩ = false ∧
    impededYears false [⟨⟨2020, 1, 1⟩, ⟨2024, 1, 2⟩⟩] ⟨2026, 12, 15⟩ = true := by
  decide

/-- Source: DL 10/2011 [corpo] art. 8 n.ºs 2–3 (vigor 1900-01-01). The designated person must reject when there is
a circumstance raising reasonable suspicion of partiality (judgment); the Conselho Deontológico exonerates on breach
of n.ºs 1–2. -/
def mustReject (impedido suspicion : Bool) : Bool := impedido || suspicion

def exonerate (impedido suspicion accepted : Bool) : Bool := mustReject impedido suspicion && accepted

/-! ## Art. 10 — request for the constitution of the tribunal -/

/-- Trigger of the filing period. -/
inductive FilingCase
  /-- n.º 1 a): acts open to autonomous challenge (facts of CPPT 102 n.ºs 1–2), or notification of the decision /
  end of the legal period for deciding a hierarchical appeal. -/
  | autonomo
  | recursoHierarquico
  /-- n.º 1 b): notification of the acts of art. 2 b) (and the revoked c)), in the remaining cases. -/
  | restantes
  deriving DecidableEq, Repr

/-- Source: DL 10/2011 [corpo] art. 10 n.º 1 a)–b) (vigor 2021-02-27). Filing period: 90 days, or 30 days. -/
def filingDays : FilingCase → Nat
  | .autonomo | .recursoHierarquico => 90
  | .restantes => 30

/-- Last day for filing: continuous count, passed from a weekend or holiday to the next working day.
Source: DL 10/2011 [corpo] art. 10 n.º 1 (vigor 2021-02-27); DL 433/1999 [anexo] art. 20 n.º 1
(vigor 2021-02-27), through art. 29 n.º 1 a). -/
def filingLast (k : FilingCase) (trigger : Nat) : Nat :=
  roll calendario.opn (trigger + filingDays k)

/-- 90 days from 31 January 2025 end on Thursday, 1 May, a holiday: the last day is Friday. -/
example : filingLast .autonomo (Date.toDays ⟨2025, 1, 31⟩) = Date.toDays ⟨2025, 5, 2⟩ := by
  decide +kernel

def filedInTime (k : FilingCase) (trigger filed : Nat) : Bool := decide (filed ≤ filingLast k trigger)

/-- Content of the request. -/
structure Request where
  idTaxpayer : Bool      -- a)
  idActs : Bool          -- b)
  idClaim : Bool         -- c)
  evidence : Bool        -- d)
  value : Bool           -- e)
  initialFeeProof : Bool -- f), first case
  fullFeeProof : Bool    -- f), second case
  intendsToDesignate : Bool -- g)

/-- Source: DL 10/2011 [corpo] art. 10 n.º 2 a)–g) (vigor 2021-02-27). The request is complete when a)–e) are
present and the fee proof matches the choice in g): initial fee if the taxpayer does not designate, full arbitration
fee if he does. -/
def requestComplete (r : Request) : Bool :=
  r.idTaxpayer && r.idActs && r.idClaim && r.evidence && r.value &&
    (if r.intendsToDesignate then r.fullFeeProof else r.initialFeeProof)

/-- Source: DL 10/2011 [corpo] art. 10 n.º 3 (vigor 2021-02-27). The president of the CAAD forwards the request to
the AT within two days of receipt. -/
def forwardBy (C : Cal) (received : Nat) : Nat := procEnd C received 2

/-- Source: DL 10/2011 [corpo] art. 10 n.º 4 (vigor 2021-02-27). An electronic notification is presumed made on the
3rd day after its elaboration, or on the next business day when that day is not one. -/
def presumedNotification (C : Cal) (elaborated : Nat) : Nat := roll C.biz (elaborated + 3)

/-- With no holidays the presumed day is 3 to 5 days after elaboration (Friday elaboration → Monday + … ). -/
theorem notificacao_presumida_limites (e : Nat) :
    e + 3 ≤ roll bizW (e + 3) ∧ roll bizW (e + 3) ≤ e + 5 := by
  refine ⟨roll_ge _ _, ?_⟩
  unfold roll
  have hw : wd (e+3) < 5 ∨ wd (e+3) = 5 ∨ wd (e+3) = 6 := by unfold wd; omega
  rcases hw with h | h | h
  · exact Nat.le_trans (firstFrom_le_of _ _ _ (e+3) (Nat.le_refl _) (by simp [bizW, h])) (by omega)
  · have : wd (e+5) < 5 := by unfold wd at *; omega
    exact firstFrom_le_of _ _ _ (e+5) (by omega) (by simp [bizW, this])
  · have : wd (e+4) < 5 := by unfold wd at *; omega
    exact Nat.le_trans (firstFrom_le_of _ _ _ (e+4) (by omega) (by simp [bizW, this])) (by omega)

/-! ## Art. 11 and 13 — designation, AT's window, constitution -/

/-- Source: DL 10/2011 [corpo] art. 13 n.º 1 (vigor 2013-01-01). The AT may revoke, ratify, reform or convert the
act within 30 days of learning of the request. -/
def atWindowEnd (C : Cal) (knowledge : Nat) : Nat := procEnd C knowledge 30

/-- Source: DL 10/2011 [corpo] art. 11 n.º 1 c) and n.º 8 (vigor 2013-01-01), with art. 13 n.º 1. Tribunal designated
by the Conselho Deontológico: constituted 10 days after the notice of the designation (or after the AT's notice of
its art. 13 decision, if later), unless a party opposes. -/
def constitutionCD (C : Cal) (designationNotice : Nat) (atDecisionNotice : Option Nat) (opposed : Bool) :
    Option Nat :=
  if opposed then none
  else some (procEnd C (max designationNotice (atDecisionNotice.getD 0)) 10)

/-- Source: DL 10/2011 [corpo] art. 11 n.ºs 3–4 (vigor 2013-01-01). The AT indicates its arbitrator within the
art. 13 n.º 1 period; if it fails, the Conselho Deontológico designates in its place and has five days to notify the
AT. Returns `true` when the AT's own indication stands. -/
def atIndicationStands (C : Cal) (knowledge : Nat) (indication : Option Nat) : Bool :=
  match indication with
  | some d => decide (d ≤ atWindowEnd C knowledge)
  | none => false

/-- Day on which the AT's arbitrator is known: its own indication, or the end of the window + 5 days (n.º 4). -/
def atArbitratorBy (C : Cal) (knowledge : Nat) (indication : Option Nat) : Nat :=
  match indication with
  | some d => if d ≤ atWindowEnd C knowledge then d else procEnd C (atWindowEnd C knowledge) 5
  | none => procEnd C (atWindowEnd C knowledge) 5

/-- Source: DL 10/2011 [corpo] art. 11 n.ºs 5–6 (vigor 2013-01-01). Five days to notify the taxpayer of the AT's
arbitrator; then the two arbitrators have 10 days from their notification to designate the third. -/
def taxpayerNotifiedBy (C : Cal) (knowledge : Nat) (indication : Option Nat) : Nat :=
  procEnd C (atArbitratorBy C knowledge indication) 5

def thirdArbitratorBy (C : Cal) (arbitratorsNotified : Nat) : Nat := procEnd C arbitratorsNotified 10

/-- Source: DL 10/2011 [corpo] art. 11 n.ºs 7–8 (vigor 2013-01-01). Party-designated collective tribunal: constituted
10 days after the communication of the third arbitrator, provided the art. 13 n.º 1 period has elapsed, unless a party
opposes. -/
def constitutionPartes (C : Cal) (knowledge communication : Nat) (opposed : Bool) : Option Nat :=
  if opposed then none
  else some (max (procEnd C communication 10) (atWindowEnd C knowledge))

/-- In the party-designated case the tribunal is never constituted before the AT's 30-day window closes, and so at
least 30 calendar days after the AT learned of the request, for every calendar. -/
theorem constituicao_apos_janela (C : Cal) (k c d : Nat) (h : constitutionPartes C k c false = some d) :
    atWindowEnd C k ≤ d ∧ k + 30 ≤ d := by
  simp [constitutionPartes] at h
  have := cpa_ge_cont C k 30
  simp [atWindowEnd, procEnd] at *
  omega

/-- When the AT misses its window, its arbitrator is known only after the window plus the CD's five days. -/
theorem at_falha_substituicao (C : Cal) (k : Nat) :
    atIndicationStands C k none = false ∧ atWindowEnd C k + 5 ≤ atArbitratorBy C k none := by
  refine ⟨rfl, ?_⟩
  simp [atArbitratorBy]; exact cpa_ge_cont C _ 5

/-- Source: DL 10/2011 [corpo] art. 13 n.º 2 (vigor 2013-01-01). After an alteration/substitution of the act the
taxpayer has 10 days to speak; the procedure continues on the new act if he says nothing or keeps his interest. -/
inductive TaxpayerReply | silence | keepsInterest | withdraws
  deriving DecidableEq, Repr

def continuesOnNewAct : TaxpayerReply → Bool
  | .silence | .keepsInterest => true
  | .withdraws => false

def replyBy (C : Cal) (notified : Nat) : Nat := procEnd C notified 10

/-- Source: DL 10/2011 [corpo] art. 13 n.ºs 1 and 3 (vigor 2013-01-01). A new tax act on the same taxpayer, tax and
period: allowed within the 30-day window (as revocation/ratification/reform/conversion/substitution), afterwards only
on new facts. -/
def newActAllowed (C : Cal) (knowledge day : Nat) (newFacts : Bool) : Bool :=
  decide (day ≤ atWindowEnd C knowledge) || newFacts

theorem novo_ato_fora_da_janela (C : Cal) (k d : Nat) (h : atWindowEnd C k < d) :
    newActAllowed C k d false = false := by
  simp [newActAllowed]; omega

/-- How the arbitral proceeding ended. -/
inductive Outcome
  | beforeConstitution
  | noMerits
  | merits
  | pending
  deriving DecidableEq, Repr

/-- Source: DL 10/2011 [corpo] art. 13 n.º 4 (vigor 2013-01-01). The request precludes reclamação, impugnação,
revision (incl. of the taxable amount), official revision or another arbitral request on the same grounds, except when
the proceeding ends before the constitution of the tribunal or without a ruling on the merits. -/
def precluded (sameGrounds : Bool) (o : Outcome) : Bool :=
  sameGrounds && !(o == .beforeConstitution || o == .noMerits)

/-- Source: DL 10/2011 [corpo] art. 13 n.º 5 (vigor 2013-01-01). Unless the law provides otherwise, the request has
the effects of a judicial challenge: suspension of the tax enforcement and suspension/interruption of the expiry and
limitation periods. -/
def hasJudicialChallengeEffects (lawOtherwise : Bool) : Bool := !lawOtherwise

/-! ## Art. 17 — AT's answer -/

/-- Source: DL 10/2011 [corpo] art. 17 n.ºs 1–2 (vigor 2019-11-16). After notice of the constitution the tribunal
gives the AT 30 days to answer (and ask for further evidence); the copy of the administrative file is due within the
same period. -/
def answerBy (C : Cal) (notified : Nat) : Nat := actEnd C notified 30

def fileCopyInTime (C : Cal) (notified sent : Nat) : Bool := decide (sent ≤ answerBy C notified)

/-- Kind of norm whose application was refused. -/
inductive NormKind | convencaoInternacional | atoLegislativo | decretoRegulamentar | outra
  deriving DecidableEq, Repr

/-- Source: DL 10/2011 [corpo] art. 17 n.º 3 (vigor 2019-11-16). On refusal to apply a norm of an international
convention, legislative act or regulatory decree for unconstitutionality or illegality, the tribunal notifies the
Ministério Público (for the appeal of Lei 28/82 art. 72 n.º 3). -/
def notifyMP (refused : Bool) (k : NormKind) : Bool := refused && k != .outra

/-! ## Art. 21 — time limit for the decision -/

/-- Source: DL 10/2011 [corpo] art. 21 n.º 2 (vigor 1900-01-01). Extensions by successive periods of two months,
with a limit of six months: the `k`-th extension (0-based) is allowed iff the total stays within six months. -/
def extensionAllowed (k : Nat) : Bool := decide (2 * (k + 1) ≤ 6)

/-- Source: DL 10/2011 [corpo] art. 21 n.ºs 1–2 (vigor 1900-01-01). Decision due six months after the start of the
process (art. 15: the constitution of the tribunal), plus two months per extension, at most three. -/
def decisionDue (start : Date) (extensions : Nat) : Date := addMonths start (6 + 2 * min extensions 3)

theorem no_maximo_tres_prorrogacoes (k : Nat) : extensionAllowed k = true ↔ k < 3 := by
  simp [extensionAllowed]; omega

/-- Chaining each extension on the previous end differs from counting from the start: from 31 August 2026, 6 months
give 28 February 2027 and two more give 28 April, while 8 months from the start give 30 April. -/
theorem prorrogacao_encadeada_difere :
    addMonths (addMonths ⟨2026, 8, 31⟩ 6) 2 = ⟨2027, 4, 28⟩ ∧ decisionDue ⟨2026, 8, 31⟩ 1 = ⟨2027, 4, 30⟩ := by
  decide

/-! ## Art. 22 — deliberation -/

/-- Source: DL 10/2011 [corpo] art. 22 n.º 1 (vigor 1900-01-01). Decision by majority of the members (a singular
arbitrator decides alone). -/
def decisionCarried (members votesFor : Nat) : Bool :=
  if members = 1 then votesFor = 1 else decide (members < 2 * votesFor)

theorem coletivo_dois_votos : decisionCarried 3 2 = true ∧ decisionCarried 3 1 = false := by decide

/-- Source: DL 10/2011 [corpo] art. 22 n.ºs 3 and 5 (vigor 1900-01-01). Signed by all arbitrators, dissenters
included (they may add a dissenting vote). -/
def properlySigned (members signatures : Nat) : Bool := signatures == members

/-- Source: DL 10/2011 [corpo] art. 22 n.º 4 (vigor 1900-01-01). The decision fixes and apportions the costs only when
the tribunal was constituted under art. 6 n.º 1 / n.º 2 a) (designation by the Conselho Deontológico). -/
def decisionFixesCosts (d : Designator) : Bool := d == .conselho

/-! ## Art. 27 — challenge -/

/-- Source: DL 10/2011 [corpo] art. 27 n.ºs 1 and 3 (vigor 2019-11-16). Challenge before the TCA within 15 days of
the notification of the decision, or, for a collective tribunal designated by the parties (art. 6 n.º 2 b)), of the
art. 23 notification; it must be communicated to the CAAD and the other party. -/
def challengeLast (d : Designator) (decisionNotice art23Notice : Nat) : Nat :=
  ccEndJuizo calendario ((if d == .partes then art23Notice else decisionNotice) + 15) 0

/-- The 15 days end on 22 July 2025, in the judicial holidays: the last day is 1 September. -/
example : challengeLast .conselho (Date.toDays ⟨2025, 7, 7⟩) 0 = Date.toDays ⟨2025, 9, 1⟩ := by
  decide +kernel

def challengeAdmissible (d : Designator) (decisionNotice art23Notice filed : Nat) (communicated : Bool) : Bool :=
  decide (filed ≤ challengeLast d decisionNotice art23Notice) && communicated

/-! ## Art. 30 — transitional option -/

/-- Source: DL 10/2011 [corpo] art. 30 n.º 1 (vigor 1900-01-01). For one year from entry into force, cases pending in
first instance for more than two years may go to a tribunal designated by the Conselho Deontológico, with waiver of
court costs. `entry` is a parameter (the DB text does not give it). -/
def transitionalEligible (entry pendingSince submitted : Date) (d : Designator) : Bool :=
  decide (entry ≤ submitted) && decide (submitted ≤ addMonths entry 12) &&
    decide (addMonths pendingSince 24 < submitted) && d == .conselho

/-- Source: DL 10/2011 [corpo] art. 30 n.º 2 (vigor 1900-01-01). The challenger must have the pending case amended or
extinguished within 60 days of the start of the arbitral process. -/
def promoteBy (arbitralStart : Nat) : Nat := arbitralStart + 60

/-- A case pending for exactly two years on the day of submission is not "há mais de dois anos" (the entry date
1 March 2011 is a hypothetical input, not read from the DB). -/
theorem pendente_exatamente_dois_anos :
    transitionalEligible ⟨2011, 3, 1⟩ ⟨2009, 6, 1⟩ ⟨2011, 6, 1⟩ .conselho = false ∧
    transitionalEligible ⟨2011, 3, 1⟩ ⟨2009, 6, 1⟩ ⟨2011, 6, 2⟩ .conselho = true := by
  decide

end Law.Acts.DL_10_2011.P007
