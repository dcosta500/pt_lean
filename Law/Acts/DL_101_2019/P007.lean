import Law.Common

/-!
# DL 101/2019, batch 007: mercury (execution of the EU Mercury Regulation)

## Articles formalized
* art. 3 (import of mercury and mercury mixtures): general prohibition, the Annex I / authorised-use exception subject
  to an APA authorisation, the conditions of the request (forms + Regulation conditions a) and b)), the 50-day
  decision period and the 5-day period to inform the exporting country.
* art. 6 (assessment of notifications of new mercury-added products / processes): the 15-day consultation period,
  the 40-day opinion period, the 120-day decision period, the 15-day window of the consulted entities and the 40-day
  window of APA to request more information, the suspension and the 90-day extinction, the 10-day transmission to the
  Commission and which content is sent (n.º 8 a)/b)).
* art. 7 (information on important sources): annual, by 31 May.
* art. 8 (traceability of mercury waste): by 31 January, records of the previous calendar year.
* art. 9 (alternative route through APA registries): available only if data are submitted by 31 January and a
  correspondence table is supplied.
* art. 10 (fees): 600 € for import authorisations, the Portaria 242/2008 fee (a parameter) for waste imports,
  10 000 € for new-product/process notifications with the 75/45/25 % SME reductions, 10-day DUC payment period.
* art. 11 (allocation and update of fees): 100 % APA for the n.º 1 fee; 60 % APA / 40 % in equal parts for the
  consulted entities for the n.º 3 fee; 60-day transfer period; yearly CPI update (CPI rates are parameters).
* art. 14 (economic contraordenações): the 14 conducts, all "grave" under the RJCE; negligence punishable.
* art. 19 (transitional rule): until 1 January 2021 art. 14 n.º 1 n) only covers amalgam separators put into service
  from the entry into force (2019-08-06).

## Modelling choices and readings
* Day periods are day indices (`Nat`) counted by whatever counting rule applies (the act does not say; the CPA rule
  is out of scope). A period of `n` days from day `t` is met by an act on a day `≤ t + n`.
* Art. 6 n.º 7: the suspension lasts from the notification of the information request to the reply; it extends the
  n.º 4 period always (the request is at the latest on day 40 < 120) and the n.º 2 period only if the request falls
  inside it. No reply within 90 days of the request (or no reply at all) extinguishes the procedure.
* Art. 10 n.º 4: firm size (micro / small / medium / other) is an input. Amounts in cents; reductions in
  milli-percent. Art. 11 n.º 4: the updated fee is kept exact as a numerator over `100000 ^ years` (the act fixes
  no rounding).
* Art. 19 "Até 1 de janeiro de 2021" is read as "for offences before 2021-01-01". Entry into force: art. 21 "no dia
  seguinte ao da sua publicação", publication in DR of 2019-08-05, so 2019-08-06.
* Judgment facts (authorised use, Regulation conditions, the art. 8 n.º 6 criteria) are `Bool` inputs.

## Findings
None.

## Notes (not findings)
* Art. 9 a) asks for submission by 31 January, while art. 7 sets 31 May for the art. 12 information: the registry
  route for art. 12 information requires an earlier date than the ordinary route (`art9_route_implies_art7`). For the
  art. 14 n.º 4 records the art. 9 date coincides with the art. 8 date (`art9_matches_art8`). Coherent.
* Art. 6: the consulted entities' n.º 5 window always closes (day ≤ 30) before APA's n.º 6 window (day 40)
  (`entity_flag_before_apa_window`); without suspension opinions are due by day 55, well before day 120
  (`opinions_before_decision`); the decision is due at the latest on day 210 when the procedure survives
  (`decision_max_210`).
* Art. 10 n.º 3/4: the reduced fees are 2 500 / 5 500 / 7 500 / 10 000 € and all the art. 11 n.º 2 shares are whole
  cents (`shares_whole_cents`).
* Art. 16 has two paragraphs numbered "2" in the DB text (the original 60/30/10 split and the 2021 RJCE wording);
  this is the superseded original paragraph kept by the consolidation, not a conflict. Art. 16 is triaged.
* RJCE coima amounts are not in the DB (only the DL 9/2021 decree is), so art. 14 encodes the classification only.
* Left out: art. 3 n.º 4 and art. 15 (organisational), art. 10 n.º 2 is only the Portaria 242/2008 reference.
-/

namespace Law.Acts.DL_101_2019.P007
open Law

/-! ## Entry into force -/

/-- Source: DL 101/2019 [corpo] art. 21 (vigor 1900-01-01). Day after publication (DR 2019-08-05). -/
def entryIntoForce : Date := ⟨2019, 8, 6⟩

/-! ## Art. 3 — import of mercury and mercury mixtures -/

/-- Facts of an import of mercury / a mercury mixture. -/
structure ImportCase where
  inAnnexI : Bool          -- listed in Annex I of the Regulation
  authorisedUseInMS : Bool -- for an authorised use in a Member State
  apaAuthorisation : Bool  -- an APA import authorisation has been issued
  deriving Repr

/-- Source: DL 101/2019 [corpo] art. 3 n.ºs 1–2 (vigor 1900-01-01). Import is prohibited, except Annex I
mercury/mixtures for an authorised use in a Member State, covered by an APA authorisation. -/
def importLawful (c : ImportCase) : Bool :=
  c.inAnnexI && c.authorisedUseInMS && c.apaAuthorisation

/-- Source: DL 101/2019 [corpo] art. 3 n.º 3 (vigor 1900-01-01). The authorisation may be issued only on a request
of an economic operator, using the forms of Implementing Decision (EU) 2017/2287, meeting conditions a) and b). -/
def authorisationIssuable (requestByOperator usesForms condA condB : Bool) : Bool :=
  requestByOperator && usesForms && condA && condB

/-- Source: DL 101/2019 [corpo] art. 3 n.º 5 (vigor 1900-01-01). APA notifies the decision within 50 days of
receipt of the request. -/
def art3DecisionOnTime (receipt notified : Nat) : Bool := notified ≤ receipt + 50

/-- Source: DL 101/2019 [corpo] art. 3 n.º 5 (vigor 1900-01-01). The exporting country's authorities are informed
within 5 days of the notification to the operators. -/
def art3InformOnTime (notified informed : Nat) : Bool := informed ≤ notified + 5

theorem import_prohibited_without_authorisation (c : ImportCase) (h : c.apaAuthorisation = false) :
    importLawful c = false := by simp [importLawful, h]

theorem art3_inform_within_55 (r n i : Nat) (h1 : art3DecisionOnTime r n = true)
    (h2 : art3InformOnTime n i = true) : i ≤ r + 55 := by
  simp [art3DecisionOnTime, art3InformOnTime] at h1 h2; omega

/-! ## Art. 6 — assessment of new products / processes -/

structure Art6Case where
  receipt : Nat              -- APA receives the art. 5 notification
  consultReceived : Nat      -- the consulted entities receive the request for an opinion
  infoReq : Option Nat       -- operator notified of an n.º 6 request for more information
  infoReply : Option Nat     -- operator's reply
  deriving Repr

/-- Source: DL 101/2019 [corpo] art. 6 n.º 1 (vigor 1900-01-01). Consultation within 15 days of receipt. -/
def consultOnTime (c : Art6Case) : Bool := c.consultReceived ≤ c.receipt + 15

/-- Source: DL 101/2019 [corpo] art. 6 n.º 5 (vigor 1900-01-01). The entities may flag the need for more
information within 15 days of receiving the request for an opinion. -/
def entityFlagOnTime (c : Art6Case) (flag : Nat) : Bool := flag ≤ c.consultReceived + 15

/-- Source: DL 101/2019 [corpo] art. 6 n.º 6 (vigor 1900-01-01). APA may request more information within 40 days
of receipt of the notification. -/
def infoReqAllowed (c : Art6Case) : Bool :=
  match c.infoReq with
  | none => true
  | some q => q ≤ c.receipt + 40

/-- Source: DL 101/2019 [corpo] art. 6 n.º 7 (vigor 1900-01-01). The procedure is extinguished if the requested
information is not supplied within 90 days of the request. -/
def extinguished (c : Art6Case) : Bool :=
  match c.infoReq, c.infoReply with
  | some _, none => true
  | some q, some a => q + 90 < a
  | none, _ => false

/-- Source: DL 101/2019 [corpo] art. 6 n.º 7 (vigor 1900-01-01). Days of suspension (request to reply). -/
def suspension (c : Art6Case) : Nat :=
  match c.infoReq, c.infoReply with
  | some q, some a => a - q
  | _, _ => 0

/-- Source: DL 101/2019 [corpo] art. 6 n.ºs 2, 7 (vigor 1900-01-01). Opinions due 40 days after receipt of the
request, suspended if the information request falls inside that period. -/
def opinionDeadline (c : Art6Case) : Nat :=
  match c.infoReq with
  | some q => if q ≤ c.consultReceived + 40 then c.consultReceived + 40 + suspension c
              else c.consultReceived + 40
  | none => c.consultReceived + 40

/-- Source: DL 101/2019 [corpo] art. 6 n.ºs 4, 7 (vigor 1900-01-01). Result notified within 120 days of receipt,
plus the suspension. -/
def decisionDeadline (c : Art6Case) : Nat := c.receipt + 120 + suspension c

/-- Source: DL 101/2019 [corpo] art. 6 n.º 8 (vigor 1900-01-01). Within 10 days of notifying the decision APA
sends the Commission the operator's notification (criteria met) or the information that they are not met. -/
inductive ToCommission | operatorNotification | criteriaNotMet
  deriving DecidableEq, Repr

/-- Source: DL 101/2019 [corpo] art. 6 n.º 8 a)–b) (vigor 1900-01-01). What is transmitted, and by when. -/
def toCommission (criteriaMet : Bool) : ToCommission :=
  if criteriaMet then .operatorNotification else .criteriaNotMet

/-- Source: DL 101/2019 [corpo] art. 6 n.º 8 (vigor 1900-01-01). Transmission within 10 days. -/
def transmitOnTime (decisionNotified sent : Nat) : Bool := sent ≤ decisionNotified + 10

theorem entity_flag_before_apa_window (c : Art6Case) (f : Nat) (h1 : consultOnTime c = true)
    (h2 : entityFlagOnTime c f = true) : f ≤ c.receipt + 30 ∧ f + 10 ≤ c.receipt + 40 := by
  simp [consultOnTime, entityFlagOnTime] at h1 h2; omega

theorem opinions_before_decision (c : Art6Case) (h : consultOnTime c = true) (hs : c.infoReq = none) :
    opinionDeadline c + 65 ≤ decisionDeadline c := by
  simp [consultOnTime] at h
  simp [opinionDeadline, decisionDeadline, suspension, hs]; omega

theorem opinion_le_decision (c : Art6Case) (h : consultOnTime c = true) :
    opinionDeadline c ≤ decisionDeadline c := by
  simp [consultOnTime] at h
  unfold opinionDeadline decisionDeadline
  split
  · split <;> omega
  · omega

theorem decision_max_210 (c : Art6Case) (hn : extinguished c = false) :
    decisionDeadline c ≤ c.receipt + 210 := by
  unfold decisionDeadline suspension
  unfold extinguished at hn
  split
  · rename_i q a hq ha; simp [hq, ha] at hn; omega
  · omega

/-! ## Arts. 7–9 — reporting dates -/

/-- Source: DL 101/2019 [corpo] art. 7 (vigor 1900-01-01). Art. 12 information sent yearly by 31 May. -/
def art7Deadline (y : Nat) : Date := ⟨y, 5, 31⟩

/-- Source: DL 101/2019 [corpo] art. 8 (vigor 1900-01-01). Records of calendar year `recYear` due by 31 January
of the following year. -/
def art8Deadline (recYear : Nat) : Date := ⟨recYear + 1, 1, 31⟩

/-- Source: DL 101/2019 [corpo] art. 9 a)–b) (vigor 1900-01-01). The registry route discharges the duty only if
data are submitted by 31 January of year `y` and a LER / Reg. 2150/2002 correspondence table is supplied. -/
def registryRouteValid (y : Nat) (submitted : Date) (correspondenceTable : Bool) : Bool :=
  decide (submitted ≤ (⟨y, 1, 31⟩ : Date)) && correspondenceTable

theorem art9_route_implies_art7 (y : Nat) (s : Date) (t : Bool)
    (h : registryRouteValid y s t = true) : s ≤ art7Deadline y := by
  simp [registryRouteValid] at h
  have h1 := h.1
  show s.key ≤ (art7Deadline y).key
  change s.key ≤ (⟨y, 1, 31⟩ : Date).key at h1
  simp [Date.key, art7Deadline] at *; omega

theorem art9_matches_art8 (recYear : Nat) (s : Date) :
    registryRouteValid (recYear + 1) s true = decide (s ≤ art8Deadline recYear) := by
  simp [registryRouteValid, art8Deadline]

/-! ## Arts. 10–11 — fees -/

inductive FirmSize | micro | small | medium | other
  deriving DecidableEq, Repr

/-- Source: DL 101/2019 [corpo] art. 10 n.º 1 (vigor 1900-01-01). Fee for an import authorisation request: 600 €. -/
def importFee : Cents := 60000

/-- Source: DL 101/2019 [corpo] art. 10 n.º 3 (vigor 1900-01-01). Fee for a new product/process notification:
10 000 €. -/
def notificationFeeBase : Cents := 1000000

/-- Source: DL 101/2019 [corpo] art. 10 n.º 4 a)–c) (vigor 1900-01-01). Reduction: 75 % micro, 45 % small,
25 % medium (milli-percent). -/
def reduction : FirmSize → Rate
  | .micro => 75000 | .small => 45000 | .medium => 25000 | .other => 0

/-- Source: DL 101/2019 [corpo] art. 10 n.ºs 3–4 (vigor 1900-01-01). Reduced notification fee in cents. -/
def notificationFee (s : FirmSize) : Cents := notificationFeeBase * (100000 - reduction s) / 100000

inductive Procedure | mercuryImport | wasteImport | newProductOrProcess
  deriving DecidableEq, Repr

/-- Source: DL 101/2019 [corpo] art. 10 n.ºs 1–4 (vigor 1900-01-01). Fee by procedure; the waste-import fee is that
of Portaria 242/2008 (n.º 2), a parameter. -/
def fee (portaria242Fee : Cents) (s : FirmSize) : Procedure → Cents
  | .mercuryImport => importFee
  | .wasteImport => portaria242Fee
  | .newProductOrProcess => notificationFee s

/-- Source: DL 101/2019 [corpo] art. 10 n.º 5 (vigor 1900-01-01). DUC paid within 10 days of its receipt. -/
def ducPaidOnTime (ducReceived paid : Nat) : Bool := paid ≤ ducReceived + 10

theorem notification_fee_values :
    notificationFee .micro = 250000 ∧ notificationFee .small = 550000 ∧
    notificationFee .medium = 750000 ∧ notificationFee .other = 1000000 := by decide

theorem notification_fee_monotone :
    notificationFee .micro < notificationFee .small ∧ notificationFee .small < notificationFee .medium ∧
    notificationFee .medium < notificationFee .other := by decide

/-- Source: DL 101/2019 [corpo] art. 11 n.º 1 (vigor 1900-01-01). The n.º 1 fee goes entirely to APA. -/
def importFeeToAPA : Cents := importFee

/-- Source: DL 101/2019 [corpo] art. 11 n.º 2 a) (vigor 1900-01-01). APA share: 60 % (exact, ×10⁻⁵ cent). -/
def apaShareScaled (f : Cents) : Int := scaled f 60000

/-- Source: DL 101/2019 [corpo] art. 11 n.º 2 b) (vigor 1900-01-01). 40 % in equal parts among the `k` consulted
entities: each gets `40 % · f / k`; returned multiplied by `k` to stay exact (×10⁻⁵ cent). -/
def entityShareTimesK (f : Cents) : Int := scaled f 40000

theorem shares_sum (f : Cents) : apaShareScaled f + entityShareTimesK f = f * 100000 := by
  simp [apaShareScaled, entityShareTimesK, scaled]; omega

theorem shares_whole_cents : ∀ s : FirmSize,
    apaShareScaled (notificationFee s) % 100000 = 0 ∧ entityShareTimesK (notificationFee s) % 100000 = 0 := by
  intro s; cases s <;> decide

/-- Source: DL 101/2019 [corpo] art. 11 n.º 3 (vigor 1900-01-01). Transfer to the entities within 60 days of the
liquidation. -/
def transferOnTime (liquidation transfer : Nat) : Bool := transfer ≤ liquidation + 60

/-- Source: DL 101/2019 [corpo] art. 11 n.º 4 (vigor 1900-01-01). Yearly CPI (excluding housing) update: the fee
after the listed yearly CPI rates (milli-percent) is `updNum base cpis / 100000 ^ cpis.length`. -/
def updNum (base : Cents) : List Rate → Int
  | [] => base
  | r :: rs => updNum base rs * (100000 + r)

theorem updNum_mono (b : Cents) (hb : 0 ≤ b) : ∀ rs : List Rate, (∀ r ∈ rs, 0 ≤ r) →
    b * 100000 ^ rs.length ≤ updNum b rs
  | [], _ => by simp [updNum]
  | r :: rs, h => by
    have ih := updNum_mono b hb rs (fun x hx => h x (List.mem_cons_of_mem _ hx))
    have hr : 0 ≤ r := h r (List.mem_cons_self ..)
    simp only [updNum, List.length_cons, Int.pow_succ]
    have hp : 0 ≤ b * 100000 ^ rs.length := Int.mul_nonneg hb (Int.pow_nonneg (by decide))
    calc b * (100000 ^ rs.length * 100000) = (b * 100000 ^ rs.length) * 100000 := by
          rw [Int.mul_assoc]
      _ ≤ updNum b rs * 100000 := Int.mul_le_mul_of_nonneg_right ih (by decide)
      _ ≤ updNum b rs * (100000 + r) :=
          Int.mul_le_mul_of_nonneg_left (Int.le_add_of_nonneg_right hr) (Int.le_trans hp ih)

/-! ## Art. 14 — economic contraordenações, and art. 19 -/

/-- Source: DL 101/2019 [corpo] art. 14 n.º 1 a)–n) (vigor 2021-07-28). The 14 conducts. -/
inductive Conduct
  | a_exportMercury | b_exportAnnexI | c_exportForRecovery | d_importAnnexI | e_importForRecovery
  | f_importASGM | g_annexIIProducts | h_newProducts | i_newProcesses | j_amalgamNotCapsules
  | k_bulkMercury | l_amalgamVulnerable | m_noSeparator | n_separatorRetention
  deriving DecidableEq, Repr

inductive Severity | leve | grave | muitoGrave
  deriving DecidableEq, Repr

/-- Source: DL 101/2019 [corpo] art. 14 n.º 1 (vigor 2021-07-28). All are "contraordenação económica grave",
punishable under the RJCE. -/
def severity (_ : Conduct) : Severity := .grave

/-- Source: DL 101/2019 [corpo] art. 14 n.º 2 (vigor 2021-07-28). Negligence is punishable (under the RJCE). -/
def negligencePunishable (_ : Conduct) : Bool := true

/-- Source: DL 101/2019 [corpo] art. 19 (vigor 1900-01-01). Until 1 January 2021, art. 14 n.º 1 n) applies only
to separators put into service from the entry into force. -/
def coveredByArt14 (c : Conduct) (offence separatorInService : Date) : Bool :=
  match c with
  | .n_separatorRetention =>
      if offence < (⟨2021, 1, 1⟩ : Date) then decide (entryIntoForce ≤ separatorInService) else true
  | _ => true

theorem old_separator_exempt_before_2021 :
    coveredByArt14 .n_separatorRetention ⟨2020, 6, 1⟩ ⟨2019, 8, 5⟩ = false ∧
    coveredByArt14 .n_separatorRetention ⟨2021, 1, 1⟩ ⟨2019, 8, 5⟩ = true := by decide

theorem transitional_only_n (c : Conduct) (hc : c ≠ .n_separatorRetention) (o s : Date) :
    coveredByArt14 c o s = true := by
  cases c <;> simp_all [coveredByArt14]

end Law.Acts.DL_101_2019.P007
