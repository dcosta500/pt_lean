import Law.Common
import Law.Majorias.Votes

/-!
# Lei 15-A/1998 (Lei Orgânica do Regime do Referendo), arts. 12 – 76 (selected)

## Articles formalized
* 12 n.º 3 (approval of the resolution by plurality, abstentions not counted) → `resolutionApproved`.
* 19 (≥ 25 mandatários, executive committee) → `representationValid`.
* 20 (processing of a popular initiative in the AR: 2 days, 20 days, 20 days, 10 plenary sessions,
  mandatory plenary vote) → `art20Admission`, `art20ProjectOnTime`, `art20AgendaOk`.
* 26, 27, 28, 34 (TC preventive review and the President's decision) → `tcSubmissionOnTime`,
  `tcDeadline`, `mayConvene`, `pracCommunicationOnTime`, `prDecisionOnTime`.
* 29, 30, 31 (TC internal steps) → `tcInternalA`, `tcInternalB`.
* 40, 52 n.º 1, 58 n.º 2, 62 n.º 1, 66 n.ºs 1, 3, 4 (pre-campaign deadlines), with art. 47
  (campaign from the 12.º day before to the antevéspera) → `campaignStart`, `preDeadlines`.
* 49 (meetings during the campaign), 50 (sound propaganda) → `meetingMayLast`, `soundAllowed`,
  `meetingAppealOnTime`.
* 52 n.º 2 – 3 (minimum number of poster locations, spaces per participant) → `locais`, `locaisR1`,
  `locaisR2`, `spacesPerLocation`.
* 58 (free broadcasting time per station type and weekday; n.º 3 sanction; n.º 4 archive) →
  `antenaMinutes`, `tvCampaignMinutes`, `localStationObligation`.
* 62 (sorteio: series = entitled participants), 63 (suspension grounds and graduation), 64 (suspension
  procedure: who may request, 24 h, 1 day) → `seriesCount`, `suspensionGround`, `suspensionValid`,
  `mayRequestSuspension`.
* 66 n.º 2 (requisition of rooms), 69 (use of leased urban buildings), 70 (telephones) →
  `mayRequisition`, `leaseUseLawful`, `phonesDue`, `phoneOnTime`.
* 74, 75 (campaign accounts) → `accountsOnTime`, `cneReviewOnTime`, `tcContasOnTime`.
* 76 (one assembly per freguesia, split when "sensivelmente superior a 1000") → `mustSplit`.

## Modelling choices and readings
* Pre-referendum time is counted in whole days before the referendum day (`k`, referendum day `0`).
  Art. 47: the campaign starts on day 12 and ends at 24 h of day 2, so "n dias antes do início da
  campanha" is day `12 + n`. Other periods are counted in days from their trigger.
* Hours are minutes of the day (`0 … 1439`). Art. 49 n.º 7 extends the 0 h 30 limit of DL 406/74
  art. 11 to 2 h; art. 50 n.º 2 then keeps sound propaganda inside such meetings lawful after 23 h
  ("Sem prejuízo do disposto no n.º 7 do artigo anterior").
* Judgment facts are `Bool` inputs: "motivo de urgência" (27), "comprovada carência" (66 n.º 2),
  "sensivelmente superior a 1000" (76 n.º 2), the content grounds of art. 63 n.º 1 a)–c), the
  gravity of the fault (63 n.º 2: the graduation itself is left to the TC; only its bounds are coded).
* Art. 20 n.º 2: "no prazo máximo de 20 dias" is read as the President's time to decide after the
  parecer (reading A); reading B (time given to the group for perfecting the text) is a separate def.
  The commission's own time in n.º 1 is fixed by the President ("no prazo que lhe cominar"): a
  parameter. Art. 75 n.º 1: the CNE's 90 days are counted from the filing of the accounts.
* Art. 12 n.º 3 reuses `Law.Majorias.Votes.plurality` (votes for > votes against).

## Findings
* `locais_gap`: art. 52 n.º 2 c) reads «Entre 1000 e 2000 eleitores - três» and d) «Acima de 2500
  eleitores, por cada fracção de 2500 eleitores - um»: for 2 001 – 2 500 electors no minimum is
  fixed at all, on either reading of d). LO 4/2000 art. 50 n.º 2 c), the local-referendum twin,
  reads «Entre 1000 e 2500 eleitores - três», but does not govern this referendum; the supletive law
  (art. 254) is the Lei Eleitoral para a Assembleia da República, whose art. 66 fixes no number. The
  wording is that of the DB; the Diário da República was not checked.

## Other theorems and notes
* `locaisR2_not_mono` is not a finding: that 2 501 electors get 2 locations, fewer than the 3 of
  art. 52 n.º 2 c) for 2 000, only holds if d) gives the *total* (reading R2; d) has no «a mais»,
  unlike LO 4/2000). If d) adds to the three of c) (reading R1), the number does not fall.
* `tcInternalA_iff`, `tcInternalA_full_infeasible`: if the 8 days of art. 31 n.º 1 run from the TC's
  receipt of the request, the plenary session can respect art. 31 n.º 2 only if admission +
  distribution + memorandum take ≤ 6 days (full use: 1 + 1 + 5 = 7); the decision may also be taken
  at a later session, and nothing forces the full times, so this is recorded as a note (as for the
  analogous LO 4/2000 rule in `Law.Eleicoes.ReferendoLocal`). `tcInternalB_fits_25`: counted from
  the memorandum, the steps plus the 5-day acórdão fit in art. 27's 25 days, even with the 2-day
  sanation of art. 29 n.º 3.
* `preDeadlines_order`: art. 66 n.º 3 (parties declare interest in rooms by day 27) comes before the
  owners' declaration of availability (n.º 1, day 22); harmless, noted.
* `tvCampaignMinutes_range`: whatever the weekday of day 12, the 11 campaign days give each TV
  station 195 – 225 minutes. `radio_blocks_sum`: the sub-slots in b)–e) add up to the daily totals.
* `suspension_possible_iff`: a suspension (≥ 1 day, ≤ days remaining) is always possible while the
  campaign lasts.
* Art. 52 n.º 2 a)/b) share 250 and b)/c) share 1000 on an inclusive reading: `locais` takes the
  lower band (as `Law.Eleicoes.ReferendoLocal.locaisR1`); noted only.

## Left out
Art. 12 n.ºs 1 – 2 (Regimento governs; content of the resolution), 29 n.ºs 1 – 2, 30 n.º 3, 31 n.º 3
addressee details, 49 n.ºs 1 – 6, 9 (who gives notices, copies), 62 n.ºs 3 – 4, 64 n.º 3, 69 n.º 2
(joint liability, no condition), 75 n.º 1 publication, are organisational detail around the coded
rules. Art. 58 n.º 5 (definition of local radio) is a `Bool` classification input.
-/

namespace Law.Acts.Lei_15_A_1998.P019

open Law

/-! ## Art. 12, 19: AR resolution and representation of the initiative -/

/-- Source: Lei 15-A/1998 [decreto] art. 12 n.º 3 (vigor 1900-01-01). The AR resolution is approved
"à pluralidade dos votos, não contando as abstenções para o apuramento da maioria": votes for exceed
votes against; abstentions are ignored. -/
def resolutionApproved (votesFor votesAgainst _abstentions : Nat) : Prop :=
  Law.Majorias.Votes.plurality votesFor votesAgainst

instance (f a b : Nat) : Decidable (resolutionApproved f a b) := by
  unfold resolutionApproved Law.Majorias.Votes.plurality; infer_instance

/-- Abstentions never change the outcome. -/
theorem abstentions_irrelevant (f a b b' : Nat) :
    resolutionApproved f a b ↔ resolutionApproved f a b' := Iff.rfl

/-- Source: Lei 15-A/1998 [decreto] art. 19 n.ºs 1–2 (vigor 1900-01-01). The initiative names at least
25 mandatários, who designate from among themselves an executive committee (non-empty subset). -/
def representationValid (mandatarios committee : Nat) (committeeAmongMandatarios : Bool) : Bool :=
  25 ≤ mandatarios && 0 < committee && committee ≤ mandatarios && committeeAmongMandatarios

/-! ## Art. 20: processing of a popular initiative in the AR (days from receipt) -/

/-- Source: Lei 15-A/1998 [decreto] art. 20 n.ºs 1–2 (vigor 1900-01-01). Reading A: the President asks
for the commission's parecer within 2 days (`ask`), the commission has the time `cominado` he sets,
and he decides on admission (or orders the text to be perfected) "no prazo máximo de 20 dias" after
receiving the parecer (`parecer` = day the parecer arrives, `decision` = day of his decision). -/
def art20Admission (ask cominado parecer decision : Nat) : Bool :=
  ask ≤ 2 && parecer ≤ ask + cominado && parecer ≤ decision && decision ≤ parecer + 20

/-- Source: Lei 15-A/1998 [decreto] art. 20 n.º 2 (vigor 1900-01-01). Reading B: the 20 days are the
maximum time granted to the group's representative for perfecting the text (from notification). -/
def art20PerfectingOnTime (notified resubmitted : Nat) : Bool :=
  notified ≤ resubmitted && resubmitted ≤ notified + 20

/-- Source: Lei 15-A/1998 [decreto] art. 20 n.ºs 4–6, 8 (vigor 1900-01-01). Once admitted (sent to the
commission on day `sent`), the commission hears the representative and drafts the projecto de
resolução "no prazo de 20 dias". -/
def art20ProjectOnTime (sent drafted : Nat) : Bool := sent ≤ drafted && drafted ≤ sent + 20

/-- Source: Lei 15-A/1998 [decreto] art. 20 n.ºs 7–8 (vigor 1900-01-01). The projecto must be scheduled
"para uma das 10 sessões plenárias seguintes" (index `s` = the s-th plenary session after receipt,
`1 ≤ s ≤ 10`), and it must be appreciated and voted in Plenário (`votedInPlenary`). -/
def art20AgendaOk (s : Nat) (votedInPlenary : Bool) : Bool := 1 ≤ s && s ≤ 10 && votedInPlenary

/-! ## Arts. 26 – 28, 34: preventive review by the TC and the President's decision -/

/-- Source: Lei 15-A/1998 [decreto] art. 26 (vigor 1900-01-01). The President submits the proposal to
the TC "Nos oito dias subsequentes à publicação da resolução"; same for a reformulated proposal:
art. 28 n.º 3 (vigor 1900-01-01) "No prazo de oito dias após a publicação". -/
def tcSubmissionOnTime (published submitted : Nat) : Bool :=
  published ≤ submitted && submitted ≤ published + 8

/-- Source: Lei 15-A/1998 [decreto] art. 27 (vigor 1900-01-01). The TC decides "no prazo de 25 dias",
which the President may shorten (to `shortened`) "por motivo de urgência". -/
def tcDeadline (urgency : Bool) (shortened : Nat) : Nat :=
  if urgency then min shortened 25 else 25

theorem tcDeadline_le_25 (u : Bool) (s : Nat) : tcDeadline u s ≤ 25 := by
  cases u <;> simp [tcDeadline] <;> omega

/-- Source: Lei 15-A/1998 [decreto] art. 28 n.ºs 1–2 (vigor 1900-01-01). If the TC finds the proposal
unconstitutional or illegal (including the rules on the electoral universe) the President cannot
promote the convocation and returns it; a reformulated proposal can be convened only after a new
favourable review (n.º 3). -/
def mayConvene (tcFoundInvalid : Bool) : Bool := !tcFoundInvalid

/-- Source: Lei 15-A/1998 [decreto] art. 28 n.º 4 (vigor 1900-01-01). For a popular initiative, the
President of the AR communicates the TC decision to the representatives "No prazo de oito dias a
contar da data do conhecimento da decisão". -/
def pracCommunicationOnTime (known communicated : Nat) : Bool :=
  known ≤ communicated && communicated ≤ known + 8

/-- Source: Lei 15-A/1998 [decreto] art. 34 (vigor 1900-01-01). The President decides on the
convocation "no prazo de 20 dias após a publicação da decisão do Tribunal Constitucional que
verifique a constitucionalidade e a legalidade"; only a favourable decision opens this period. -/
def prDecisionOnTime (tcFoundInvalid : Bool) (tcPublished decided : Nat) : Bool :=
  mayConvene tcFoundInvalid && tcPublished ≤ decided && decided ≤ tcPublished + 20

/-- From publication of the resolution, the TC decision is due within 8 + 25 = 33 days at most. -/
theorem tc_decision_bound (pub sub dec : Nat) (u : Bool) (s : Nat)
    (h1 : tcSubmissionOnTime pub sub = true) (h2 : dec ≤ sub + tcDeadline u s) : dec ≤ pub + 33 := by
  have := tcDeadline_le_25 u s
  simp [tcSubmissionOnTime] at h1; omega

/-! ## Arts. 29 – 31: internal steps at the TC (days after receipt of the request) -/

/-- Source: Lei 15-A/1998 [decreto] art. 29 n.º 3 (vigor 1900-01-01) admission "É de um dia o prazo",
sanation by the President of the Republic "no prazo de dois dias"; art. 30 n.ºs 1–2 (vigor 1900-01-01)
distribution "no prazo de um dia", memorandum "no prazo de cinco dias"; art. 31 n.ºs 1–2 (vigor
1900-01-01) plenary session "no prazo de oito dias a contar da data do recebimento do pedido",
decision "não deve ser proferida antes de decorridos dois dias sobre a entrega das cópias do
memorando". Reading A: the 8 days run from the TC's receipt of the request (day 0); `a, d, m` are the
days used for admission (incl. any sanation), distribution and memorandum, `D` the decision day. -/
def tcInternalA (a d m D : Nat) : Prop := a + d + m + 2 ≤ D ∧ D ≤ 8

/-- Legal maxima for the steps (art. 29 n.º 3: 1 day, + 2 for sanation; art. 30: 1 and 5 days). -/
def stepsLawful (sanation : Bool) (a d m : Nat) : Prop :=
  a ≤ (if sanation then 1 + 2 + 1 else 1) ∧ d ≤ 1 ∧ m ≤ 5

/-- Reading B: the 8 days run from the President's receipt of the memorandum copy (art. 31 n.º 1
"Com a entrega ao Presidente … da cópia do memorando"). Acórdão within 5 days (art. 31 n.º 3). -/
def tcInternalB (a d m D : Nat) : Prop := a + d + m + 2 ≤ D ∧ D ≤ a + d + m + 8

theorem tcInternalA_iff (a d m : Nat) : (∃ D, tcInternalA a d m D) ↔ a + d + m ≤ 6 := by
  unfold tcInternalA; constructor
  · rintro ⟨D, h1, h2⟩; omega
  · intro h; exact ⟨8, by omega, by omega⟩

/-- With every step at its legal maximum (1 + 1 + 5), reading A leaves no lawful decision day. -/
theorem tcInternalA_full_infeasible : ¬ ∃ D, tcInternalA 1 1 5 D := by
  rw [tcInternalA_iff]; omega

/-- Under reading B the earliest decision plus the 5-day acórdão always fits in art. 27's 25 days,
even with a sanation round. -/
theorem tcInternalB_fits_25 (s : Bool) (a d m : Nat) (h : stepsLawful s a d m) :
    ∃ D, tcInternalB a d m D ∧ D + 5 ≤ 25 := by
  refine ⟨a + d + m + 2, by unfold tcInternalB; omega, ?_⟩
  unfold stepsLawful at h; cases s <;> simp at h <;> omega

/-! ## Pre-campaign timetable (days before the referendum day) -/

/-- Source: Lei 15-A/1998 [decreto] art. 47 (vigor 1900-01-01) "O período de campanha para referendo
inicia-se no 12.º dia anterior e finda às 24 horas da antevéspera do dia do referendo". -/
def campaignStart : Nat := 12
/-- Source: Lei 15-A/1998 [decreto] art. 47 (vigor 1900-01-01). Last campaign day (antevéspera). -/
def campaignEnd : Nat := 2

/-- Day `k` before the referendum is a campaign day (art. 47). -/
def inCampaign (k : Nat) : Bool := campaignEnd ≤ k && k ≤ campaignStart

/-- Deadlines (latest day `before` the referendum).
Source: Lei 15-A/1998 [decreto] art. 40 (vigor 2005-09-09) "Até ao 30.º dia anterior" (party
declaration to the CNE); art. 52 n.º 1 (vigor 1900-01-01) "até três dias antes do início de campanha"
(poster spaces); art. 58 n.º 2 (vigor 2026-07-24) "Até 10 dias antes da abertura da campanha"
(stations' schedules to the CNE); art. 62 n.º 1 (vigor 1900-01-01) "até três dias antes do início da
campanha" (sorteio and communication); art. 66 n.ºs 1, 3, 4 (vigor 1900-01-01) "até 10 dias antes"
(owners' declaration), "até 15 dias antes" (participants' interest), "Até três dias antes" (câmara
assigns days and hours). -/
def preDeadlines : List (String × Nat) :=
  [("40", 30), ("52.1", campaignStart + 3), ("58.2", campaignStart + 10), ("62.1", campaignStart + 3),
   ("66.1", campaignStart + 10), ("66.3", campaignStart + 15), ("66.4", campaignStart + 3)]

/-- An act due under deadline `before` done on day `k` before the referendum is on time. -/
def onTime (before k : Nat) : Bool := before ≤ k

/-- Ordering: party declarations (art. 40) precede every other deadline; the interest declaration of
art. 66 n.º 3 precedes the owners' availability (n.º 1), which precedes the assignment (n.º 4). -/
theorem preDeadlines_order :
    (∀ x ∈ preDeadlines, x.2 ≤ 30) ∧ campaignStart + 15 > campaignStart + 10 ∧
    campaignStart + 10 > campaignStart + 3 := by decide

/-! ## Arts. 49 – 50: meetings and sound propaganda (minutes of the day) -/

/-- Source: DL 406/1974 [corpo] art. 11 (vigor 1900-01-01) open-air meetings "não poderão prolongar-se
para além das 0,30 horas, salvo se realizadas em recinto fechado …". Limit in minutes after midnight. -/
def dl406Limit : Nat := 30

/-- Source: Lei 15-A/1998 [decreto] art. 49 n.º 7 (vigor 1900-01-01) "O limite a que alude o artigo
11.º do Decreto-Lei n.º 406/74 … é alargado até às 2 horas." Campaign meeting limit (minutes). -/
def campaignMeetingLimit : Nat := 120

/-- A meeting may still be running at minute `t` after midnight (`t < 8 h` encoded as early hours):
closed venues are not limited; otherwise up to the limit (DL 406/74 art. 11 as extended by art. 49
n.º 7 during the campaign, art. 49 n.º 1 "para fins a ela atinentes"). -/
def meetingMayLast (campaign closedVenue : Bool) (t : Nat) : Bool :=
  closedVenue || t ≤ (if campaign then campaignMeetingLimit else dl406Limit)

/-- Source: Lei 15-A/1998 [decreto] art. 50 n.ºs 1–2 (vigor 1900-01-01). Sound propaganda needs no
authorisation; it is not admitted "antes das 8 nem depois das 23 horas", "Sem prejuízo do disposto no
n.º 7 do artigo anterior": inside a campaign meeting it is lawful until 2 h. `m` = minute of the day. -/
def soundAllowed (inCampaignMeeting : Bool) (m : Nat) : Bool :=
  (480 ≤ m && m ≤ 1380) || (inCampaignMeeting && (1380 ≤ m || m ≤ campaignMeetingLimit))

/-- The meeting exception adds exactly the window 23 h – 2 h. -/
theorem sound_exception_window (m : Nat) (hm : m < 1440) :
    (soundAllowed true m = true ∧ soundAllowed false m = false) ↔
      (1380 < m ∨ (m ≤ 120)) := by
  simp [soundAllowed, campaignMeetingLimit]; omega

/-- Source: Lei 15-A/1998 [decreto] art. 49 n.º 8 (vigor 1900-01-01). The appeal of DL 406/74 art. 14
n.º 1 "é interposto no prazo de um dia para o Tribunal Constitucional". -/
def meetingAppealOnTime (decision appeal : Nat) : Bool := decision ≤ appeal && appeal ≤ decision + 1

/-! ## Art. 52: poster locations -/

/-- Source: Lei 15-A/1998 [decreto] art. 52 n.º 2 (vigor 1900-01-01) "a) Até 250 eleitores - um;
b) Entre 250 e 1000 eleitores - dois; c) Entre 1000 e 2000 eleitores - três; d) Acima de 2500
eleitores, por cada fracção de 2500 eleitores - um." Bands a)–c) only; `none` = no band applies. -/
def locaisBands (n : Nat) : Option Nat :=
  if n ≤ 250 then some 1 else if n ≤ 1000 then some 2 else if n ≤ 2000 then some 3 else none

/-- Reading R1 of d): one more location per started fraction of 2 500 above 2 500. -/
def locaisR1 (n : Nat) : Option Nat :=
  if n ≤ 2500 then locaisBands n else some (3 + (n - 2500 + 2499) / 2500)

/-- Reading R2 of d) (literal, no "a mais"): one location per started fraction of 2 500, in total. -/
def locaisR2 (n : Nat) : Option Nat :=
  if n ≤ 2500 then locaisBands n else some ((n + 2499) / 2500)

/-- Finding: for 2 001 – 2 500 electors neither reading fixes any minimum. -/
theorem locais_gap (n : Nat) :
    (locaisR1 n = none ↔ 2000 < n ∧ n ≤ 2500) ∧ (locaisR2 n = none ↔ 2000 < n ∧ n ≤ 2500) := by
  unfold locaisR1 locaisR2 locaisBands
  constructor <;> constructor <;> intro h <;>
    (repeat' split at h) <;> (try simp_all) <;> (try omega) <;>
    (repeat' split) <;> simp_all <;> omega

/-- Not a finding, because it depends on reading R2 of d): 2 501 electors get fewer locations than
2 000 only if d) gives the total, not if it adds to the three of c) (R1). -/
theorem locaisR2_not_mono : locaisR2 2501 = some 2 ∧ locaisR2 2000 = some 3 := by decide

/-- Source: Lei 15-A/1998 [decreto] art. 52 n.º 3 (vigor 1900-01-01). Each location has as many spaces
"quantos os partidos e grupos de cidadãos eleitores regularmente constituídos intervenientes". -/
def spacesPerLocation (parties groups : Nat) : Nat := parties + groups

/-! ## Art. 58: free broadcasting time -/

/-- Station types of art. 58 n.º 1 a)–e). -/
inductive Station | tv | rdp | privNationalRadio | privRegionalRadio | privLocalRadio
  deriving DecidableEq, Repr

/-- Source: Lei 15-A/1998 [decreto] art. 58 n.º 1 a)–e) (vigor 2026-07-24). Daily minutes reserved;
TV: "De segunda-feira a sexta-feira, quinze minutos … aos sábados e domingos, trinta minutos";
RDP "Sessenta minutos diários"; private national radio "Sessenta minutos diários"; regional and local
radio "Trinta minutos diários". `weekend` = Saturday or Sunday. -/
def antenaMinutes : Station → Bool → Nat
  | .tv, weekend => if weekend then 30 else 15
  | .rdp, _ => 60
  | .privNationalRadio, _ => 60
  | .privRegionalRadio, _ => 30
  | .privLocalRadio, _ => 30

/-- Source: Lei 15-A/1998 [decreto] art. 58 n.º 1 b)–e) (vigor 2026-07-24). Radio sub-slots: b) 20
(7–12 h), 20 (12–19 h), 20 (19–24 h); c) 20 (7–12 h), 40 (19–24 h); d), e) two blocks of 15 (7–12 h,
19–24 h). -/
def radioSlots : Station → List Nat
  | .tv => []
  | .rdp => [20, 20, 20]
  | .privNationalRadio => [20, 40]
  | .privRegionalRadio => [15, 15]
  | .privLocalRadio => [15, 15]

theorem radio_blocks_sum :
    ∀ s, s ≠ .tv → (radioSlots s).foldl (· + ·) 0 = antenaMinutes s false := by
  intro s h; cases s <;> simp_all [radioSlots, antenaMinutes]

/-- Total TV minutes over the campaign (days 12 … 2 before the referendum, art. 47), given the weekday
`w0` (0 = Monday … 6 = Sunday, as `Law.Date.weekday`) of the first campaign day. -/
def tvCampaignMinutes (w0 : Nat) : Nat :=
  ((List.range (campaignStart - campaignEnd + 1)).map
    (fun i => antenaMinutes .tv ((w0 + i) % 7 ≥ 5))).foldl (· + ·) 0

theorem tvCampaignMinutes_range (w0 : Nat) (h : w0 < 7) :
    195 ≤ tvCampaignMinutes w0 ∧ tvCampaignMinutes w0 ≤ 225 := by
  have : ∀ w, w < 7 → 195 ≤ tvCampaignMinutes w ∧ tvCampaignMinutes w ≤ 225 := by decide
  exact this w0 h

/-- Source: Lei 15-A/1998 [decreto] art. 58 n.ºs 2–3 (vigor 2026-07-24). A local radio station (e)
that did not communicate its schedule to the CNE by 10 days before the campaign is not obliged to
carry campaign material other than what the CNE sends, and loses the art. 187 indemnity. Returns
(full obligation, entitled to indemnity). -/
def localStationObligation (s : Station) (communicated : Bool) : Bool × Bool :=
  if s = .privLocalRadio ∧ communicated = false then (false, false) else (true, true)

/-- Source: Lei 15-A/1998 [decreto] art. 58 n.º 4 (vigor 2026-07-24). Broadcasts are archived "pelo
prazo de um ano" (days from the broadcast, 365 as a modelling choice for a year). -/
def mustKeepRecord (broadcast today : Nat) : Bool := broadcast ≤ today && today ≤ broadcast + 365

/-! ## Arts. 62 – 64: sorteio and suspension of broadcasting time -/

/-- Source: Lei 15-A/1998 [decreto] art. 62 n.º 2 (vigor 1900-01-01). The CNE organises "tantas séries
de emissões quantos os partidos e grupos de cidadãos eleitores que a elas tenham direito". -/
def seriesCount (entitledParties entitledGroups : Nat) : Nat := entitledParties + entitledGroups

/-- Source: Lei 15-A/1998 [decreto] art. 63 n.º 1 a)–c) (vigor 1900-01-01). Grounds for suspension. -/
def suspensionGround (defamationOrIncitement commercialAdvertising abusiveDiversion : Bool) : Bool :=
  defamationOrIncitement || commercialAdvertising || abusiveDiversion

/-- Source: Lei 15-A/1998 [decreto] art. 63 n.º 2 (vigor 1900-01-01). The suspension "é graduada entre
um dia e o número de dias que a campanha ainda durar" and covers all stations. `k` = day before the
referendum on which it starts; remaining campaign days = `k - 1` (through day 2). -/
def suspensionValid (ground : Bool) (k days : Nat) : Bool :=
  ground && inCampaign k && 1 ≤ days && days ≤ k - 1

theorem suspension_possible_iff (k : Nat) :
    (∃ d, suspensionValid true k d = true) ↔ inCampaign k = true := by
  simp only [suspensionValid, inCampaign, campaignEnd, campaignStart, Bool.true_and,
    Bool.and_eq_true, decide_eq_true_eq]
  constructor
  · rintro ⟨d, ⟨h1, _⟩, _⟩; exact h1
  · intro h; exact ⟨1, ⟨h, by omega⟩, by omega⟩

/-- Requesters of art. 64 n.º 1. -/
inductive Requester | cne | party (id : Nat) | citizenGroup (id : Nat)
  deriving DecidableEq

/-- Source: Lei 15-A/1998 [decreto] art. 64 n.º 1 (vigor 1900-01-01). Only the Ministério Público files
the request with the TC, on its own initiative or at the request of the CNE "ou de qualquer outro
partido ou grupo de cidadãos interveniente" (`target` = the entity whose time would be suspended). -/
def mayRequestSuspension (target : Requester) : Requester → Bool
  | .cne => true
  | r => decide (r ≠ target)

/-- Source: Lei 15-A/1998 [decreto] art. 64 n.ºs 2, 4 (vigor 1900-01-01). Contest "no prazo de vinte e
quatro horas" (hours after notification); the TC "decide no prazo de um dia" (hours after the
filing, 24). -/
def suspensionProcedureOnTime (notifiedH contestH filedH decidedH : Nat) : Bool :=
  notifiedH ≤ contestH && contestH ≤ notifiedH + 24 && filedH ≤ decidedH && decidedH ≤ filedH + 24

/-! ## Arts. 66, 69, 70: rooms, leased buildings, telephones -/

/-- Source: Lei 15-A/1998 [decreto] art. 66 n.º 2 (vigor 1900-01-01). Without a declaration and "em caso
de comprovada carência" the câmara may requisition rooms, without prejudice to their normal or
programmed activity. -/
def mayRequisition (ownerDeclared provenShortage clashesWithProgrammed : Bool) : Bool :=
  !ownerDeclared && provenShortage && !clashesWithProgrammed

/-- Source: Lei 15-A/1998 [decreto] art. 69 n.º 1 (vigor 1900-01-01). From publication of the
convocation decree (`decree`) "até 20 dias após a sua realização" (`ref` = referendum day), a tenant
may use the building for the campaign, including by sublease "por valor não excedente ao da renda",
whatever the lease says. Days are absolute day numbers; amounts in cents. -/
def leaseUseLawful (decree ref day : Nat) (sublease : Bool) (subRent rent : Cents) : Bool :=
  decree ≤ day && day ≤ ref + 20 && (!sublease || decide (subRent ≤ rent))

/-- Source: Lei 15-A/1998 [decreto] art. 70 n.º 1 (vigor 1900-01-01). One free telephone "por cada
município em que realizem actividades de campanha". -/
def phonesDue (municipalitiesWithActivity : Nat) : Nat := municipalitiesWithActivity

/-- Source: Lei 15-A/1998 [decreto] art. 70 n.º 2 (vigor 1900-01-01). Requests are possible from the
convocation; installation "no prazo de cinco dias a contar do requerimento". Returns whether the
request is admissible and the installation day is on time. -/
def phoneOnTime (convocation request installed : Nat) : Bool :=
  convocation ≤ request && request ≤ installed && installed ≤ request + 5

/-! ## Arts. 74 – 75: campaign accounts (days) -/

/-- Source: Lei 15-A/1998 [decreto] art. 74 (vigor 1900-01-01). Accounts "No prazo máximo de 90 dias a
partir da proclamação oficial dos resultados". -/
def accountsOnTime (proclamation filed : Nat) : Bool :=
  proclamation ≤ filed && filed ≤ proclamation + 90

/-- Source: Lei 15-A/1998 [decreto] art. 75 n.ºs 1–2 (vigor 1900-01-01). The CNE assesses "no prazo de
90 dias" (from filing, modelling choice); on irregularities new accounts are due "no prazo de 15 dias"
after notification. -/
def cneReviewOnTime (filed reviewed : Nat) (irregular : Bool) (notified refiled : Nat) : Bool :=
  filed ≤ reviewed && reviewed ≤ filed + 90 &&
    (!irregular || (notified ≤ refiled && refiled ≤ notified + 15))

/-- Source: Lei 15-A/1998 [decreto] art. 75 n.º 3 (vigor 1900-01-01). If the new accounts still show
irregularities "insusceptíveis de suprimento imediato", the CNE sends them to the Tribunal de Contas,
which rules "no prazo de 30 dias". Returns whether the TdC must be seized and has ruled on time. -/
def tcContasOnTime (stillIrregular notCurable : Bool) (sent ruled : Nat) : Bool :=
  !(stillIrregular && notCurable) || (sent ≤ ruled && ruled ≤ sent + 30)

/-! ## Art. 76: polling assemblies -/

/-- Source: Lei 15-A/1998 [decreto] art. 76 n.ºs 1–2 (vigor 2020-11-12). One assembly per freguesia; it
is divided into sections when the number of electors is "sensivelmente superior a 1000" (judgment
input, only possible above 1000), each section aiming not to exceed that number. -/
def mustSplit (electors : Nat) (sensiblyAbove1000 : Bool) : Bool := 1000 < electors && sensiblyAbove1000

/-- Minimal number of sections keeping each at ≤ 1000 electors (the "sempre que possível" target). -/
def sectionsTarget (electors : Nat) : Nat := (electors + 999) / 1000

theorem sectionsTarget_fits (n : Nat) : n ≤ 1000 * sectionsTarget n := by
  unfold sectionsTarget; omega

end Law.Acts.Lei_15_A_1998.P019
