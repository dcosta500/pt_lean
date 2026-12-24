import Law.Common
import Law.Prazos.Counting

/-!
# LO 1/2001 [anexo] (eleição dos órgãos das autarquias locais), arts. 93-95, 102, 105-107, 109-112, 118-119,
# 121, 123, 126, 141, 147-148, 150, 154, 159, 164, 168

## Articles formalized (all in the batch)
* art. 93 (printing of ballots: paper by day -43, symbols by day -40, printers chosen by day -60),
* art. 94 (display of proofs by day -33 for three days, 24 h complaints/appeals, when printing may start),
* art. 95 (ballots per polling station: electors + 10 %; return on the day after the election),
* art. 102 (secrecy of the vote, 50 m),
* art. 105 (opening: 7h30-8h discharge of early votes, opening at 8h),
* art. 106 (cases where the polling station cannot open), art. 107 (two hours to remedy irregularities),
* art. 109 (interruption, 3 hours, non-resumption), art. 110 (closing at 19h), art. 111 (postponement to day +7 / +14),
* art. 112 (early votes opened at 7h30), art. 118 (early vote for professional reasons: window day -10..-5, posting by -4),
* art. 119 (early vote for hospitalised voters and prisoners: day -20, -17, -16, -14, -13..-10),
* art. 121 n.º 4 (absolute majority of the members present, casting vote), art. 123 (propaganda ban, 50 m),
* art. 126 (media and pollsters), art. 141 (number of counting assemblies), art. 147 (counting starts 9h of day +2),
* art. 148 n.º 2 (48 h for a new meeting), art. 150 (proclamation by day +4), art. 154 (CNE map in 30 days),
* art. 159 (appeal procedure deadlines), art. 164 (accessory penalty 6 months to 5 years), art. 168 (ineligible candidate).

## Modelling choices and readings
* Days are `Nat` day numbers, `e` being the election day. "Até ao n.º dia anterior ao da eleição" is read as
  `d + n ≤ e` (the n-th day before is itself still in time); "entre o 10.º e o 5.º dias anteriores" as `d + 10 ≥ e ≥ d + 5`... that is
  `5 ≤ e - d ≤ 10`, bounds inclusive. Times of day are minutes after midnight (7h30 = 450, 8h = 480, 19h = 1140).
* What is counted back from the election («até ao n.º dia anterior») does not move, so that at least
  those days are left.
* Periods in days are counted by art. 229: «Os prazos previstos na presente lei são contínuos»
  (n.º 1), and where public services take part the end «considera-se referido ao termo do horário
  normal dos competentes serviços» (n.º 2). They run on Saturdays, Sundays and holidays. The day of
  the event is out (read from art. 279 b) of the Código Civil, since the act does not say so).
* A period of 24, 48 or 72 hours for an act in court (`termoHoras`) is counted hour by hour, from
  the minute of the event. If the court is closed when it ends, the end moves to the opening of the
  next day on which it is open (art. 231 and CPC art. 138 n.º 2). This is a reading, the settled
  case law of the Tribunal Constitucional, which decides these appeals:
  - Acórdão 444/2005 (https://www.tribunalconstitucional.pt/tc/acordaos/20050444.html), on the 48
    hours of art. 31 n.º 2. It says that the court had held so several times, and cites, among
    others, 689/97, 693/97, 1/98, 6/98 and 439/2005;
  - Acórdãos 486/2017, 491/2017 and 524/2017, on the 48 hours of art. 29 n.º 1. The first two
    do not apply art. 229 n.º 2 to these periods, and move an end after the closing hour too.
* The rulings are on what the parties lodge. The periods in hours of this module for a decision are
  read in the same way.
* The alternatives for those periods:
  - they end when the court closes on the first, second or third day after the event, by art. 229
    n.º 2 and art. 279 d) of the Código Civil, for which 24 or 48 hours are one or two days
    (`atoNoPrazo`). With 48 hours from Monday at 10:00, an act on Wednesday at 16:00, 54 hours
    later, is late here and in time there;
  - the hour of the event is left out (art. 279 b) of the Código Civil), which gives up to one hour
    more. Acórdão 439/2005 admits it; 524/2017 counts from the minute of the notification.
* The end of a period in days for an act in court (`termoPrazo`) moves to the next day on which the
  court is open. This is a reading: art. 229 is silent, and art. 231 applies to acts in court the
  Código de Processo Civil except art. 139 n.os 4 and 5, and so also art. 138 n.º 2. The suspension
  of art. 138 n.º 1 in the court holidays yields to art. 229 n.º 1. The alternative is that nothing
  moves, which is `termoPrazo` with a court open every day.
* The 48 hours for the new meeting of the counting assembly (art. 148 n.º 2) are not for an act in
  court, so art. 231 does not reach them. They are counted hour by hour and do not move: the
  assembly has no normal hours to which art. 229 n.º 2 could refer the end.
* Not in court either, and so not moved: the 30 days of the CNE (art. 154), the three days of
  display (art. 94 n.º 1) and the acts set for a day by number (arts. 95 n.º 2, 111, 147, 150).
* The periods are those of the general elections. In by-elections art. 228 shortens by 25 % «os
  prazos em dias», and so not those of 24, 48 or 72 hours (batch 036).
* Judgment facts ("grave perturbação", "grave calamidade", whether an irregularity is "superável") are `Bool` inputs.
* Art. 95 n.º 1: "em número igual ao dos eleitores mais 10 %" is read as at least `1.1 × electors`, exactly
  (`10 * b ≥ 11 * e`); the text gives no rounding rule.
* Art. 118 n.º 10 / 119 n.º 7: "até à hora prevista no n.º 1 do artigo 105.º" names a window 7h30-8h (descarga); we read it
  as: delivered no later than 8h (480), the end of that window. This is a reading, not statutory text.
* Art. 121 n.º 4: "maioria absoluta dos membros presentes ... tendo o presidente voto de desempate": a decision passes if more
  than half of those present are in favour, or exactly half are and the president is on that side.
* Art. 126 n.º 2 "a distância inferior à referida" is strict (`< 50 m`), whereas art. 102 n.º 2 and 123 n.º 1 say "até à
  distância de 50 m" (inclusive); `exact_50m_boundary` shows the one-metre-point overlap. We do not call it a finding: art. 126 n.º 2 only
  regulates polls and the text of art. 102 n.º 3 sends to it.

## Findings
None.

## Left out
Art. 94 n.º 1 "tendo em atenção o grau de qualidade ..." (judgment of the judge), arts. 105 n.º 3, 112 n.º 2-3, 118 n.º 2-8,
119 n.º 1-3 content of envelopes and documents (procedure without a decidable condition beyond the deadlines encoded),
art. 111 n.º 4 (the mayor may appoint table members: encoded as `mayorMayAppointMembers`), art. 154 a)-g) content of the map
(encoded as the deadline only), art. 159 n.º 1, 5 (content of petition, subsidiary law), art. 164 list of constitutional rights.
-/

namespace Law.Acts.LO_1_2001.P033

open Law.Prazos (roll roll_mono)

/-! ## Counting of periods (arts. 229 and 231) -/

/-- The court competent for the act: `aberto` says on which days it is open to the public,
`abertura` and `fecho` are the minutes at which it normally opens and closes. -/
structure Tribunal where
  aberto : Nat → Bool
  abertura : Nat
  fecho : Nat

/-- The moment of an act: its day and the minute of that day. -/
structure Momento where
  dia : Nat
  minuto : Nat
  deriving DecidableEq

/-- Minutes since 00:00 of day 0. -/
def Momento.instante (m : Momento) : Nat := m.dia * 1440 + m.minuto

/-- Source: LO 1/2001 [anexo] art. 229 n.º 1 (vigor 1900-01-01), art. 231 (vigor 2017-05-03); Lei
41/2013 [anexo] art. 138 n.º 2 (vigor 1900-01-01). Last day of a period of `dias` consecutive days
for an act in court, moved to the next day on which the court is open if it is closed on the last
one. -/
def termoPrazo (T : Tribunal) (evento dias : Nat) : Nat := roll T.aberto (evento + dias)

/-- Source: LO 1/2001 [anexo] art. 229 n.ºs 1, 2 (vigor 1900-01-01), art. 231 (vigor 2017-05-03).
An act in court with a period in days is in time from the day of the event on, before the last day
or, on it, until the court closes. -/
def atoNoPrazo (T : Tribunal) (evento dias : Nat) (ato : Momento) : Bool :=
  decide (evento ≤ ato.dia) && (decide (ato.dia < termoPrazo T evento dias) ||
    (decide (ato.dia = termoPrazo T evento dias) && decide (ato.minuto ≤ T.fecho)))

/-- Source: LO 1/2001 [anexo] art. 229 n.º 1 (vigor 1900-01-01); LO 1/2001 [anexo] art. 231 (vigor
2017-05-03); Lei 41/2013 [anexo] art. 138 n.º 2 (vigor 1900-01-01). End of a period of `horas`
hours for an act in court, counted hour by hour. If the court is then closed, it is the opening of
the next day on which it is open. -/
def termoHoras (T : Tribunal) (evento : Momento) (horas : Nat) : Momento :=
  let fim := evento.instante + 60 * horas
  let dia := fim / 1440
  let minuto := fim % 1440
  let util := roll T.aberto (if T.fecho < minuto then dia + 1 else dia)
  if util = dia then ⟨dia, max minuto T.abertura⟩ else ⟨util, T.abertura⟩

/-- Source: LO 1/2001 [anexo] art. 229 n.º 1 (vigor 1900-01-01); LO 1/2001 [anexo] art. 231 (vigor
2017-05-03). An act in court with a period in hours is in time from the event until `termoHoras`.
-/
def atoNasHoras (T : Tribunal) (evento : Momento) (horas : Nat) (ato : Momento) : Bool :=
  decide (evento.instante ≤ ato.instante) &&
    decide (ato.instante ≤ (termoHoras T evento horas).instante)

/-- `d` is at least `n` days before election day `e` (the n-th day before is still in time). -/
def atLeastBefore (d e n : Nat) : Prop := d + n ≤ e

instance (d e n : Nat) : Decidable (atLeastBefore d e n) := by unfold atLeastBefore; infer_instance

/-- `d` lies between the `hi`-th and `lo`-th day before `e` (both inclusive). -/
def betweenBefore (d e hi lo : Nat) : Prop := d + hi ≥ e ∧ d + lo ≤ e

instance (d e hi lo : Nat) : Decidable (betweenBefore d e hi lo) := by unfold betweenBefore; infer_instance

/-! ## Art. 93 -/

/-- Source: LO 1/2001 [anexo] art. 93 n.º 1 (vigor 2017-05-03). Paper for the ballots reaches the mayor by the 43rd day before the election. -/
def paperDeliveryInTime (sentDay electionDay : Nat) : Prop := atLeastBefore sentDay electionDay 43

/-- Source: LO 1/2001 [anexo] art. 93 n.º 2 (vigor 2017-05-03). Parties' names, acronyms and symbols are sent by the 40th day before the election. -/
def symbolsDeliveryInTime (sentDay electionDay : Nat) : Prop := atLeastBefore sentDay electionDay 40

/-- Source: LO 1/2001 [anexo] art. 93 n.º 3 (vigor 2017-05-03). Printers chosen by the 60th day before the election; the preference
for the municipality or district is only a preference ("preferencialmente") and is not a condition. -/
def printersChosenInTime (chosenDay electionDay : Nat) : Prop := atLeastBefore chosenDay electionDay 60

/-- The statutory chain of deadlines of art. 93 is strictly ordered: printers (60) < paper (43) < symbols (40) in days
before the election, i.e. printers are chosen first. -/
theorem art93_order : 40 < 43 ∧ 43 < 60 := by decide

/-! ## Art. 94 -/

/-- Source: LO 1/2001 [anexo] art. 94 n.º 1 (vigor 2017-05-03). Proofs displayed from the 33rd day before the election at the latest,
for at least three days. -/
def proofsDisplayOk (startDay durationDays electionDay : Nat) : Prop :=
  atLeastBefore startDay electionDay 33 ∧ 3 ≤ durationDays

/-- Source: LO 1/2001 [anexo] art. 94 n.º 1 (vigor 2017-05-03); LO 1/2001 [anexo] art. 229 n.º 1;
LO 1/2001 [anexo] art. 231. A complaint is in time if lodged within 24 hours, counted from the start
of the display (`exposicao`). -/
def proofComplaintInTime (T : Tribunal) (exposicao reclamacao : Momento) : Prop :=
  atoNasHoras T exposicao 24 reclamacao = true

/-- Source: LO 1/2001 [anexo] art. 94 n.º 1 (vigor 2017-05-03); LO 1/2001 [anexo] art. 229 n.º 1;
LO 1/2001 [anexo] art. 231. The judge decides within the same period of 24 hours, counted from the
complaint. -/
def proofComplaintDecisionInTime (T : Tribunal) (reclamacao decisao : Momento) : Prop :=
  atoNasHoras T reclamacao 24 decisao = true

/-- Source: LO 1/2001 [anexo] art. 94 n.º 2 (vigor 2017-05-03); LO 1/2001 [anexo] art. 229 n.º 1;
LO 1/2001 [anexo] art. 231. Appeal to the Tribunal Constitucional within 24 hours of the decision.
-/
def proofAppealInTime (T : Tribunal) (decisao recurso : Momento) : Prop :=
  atoNasHoras T decisao 24 recurso = true

/-- Source: LO 1/2001 [anexo] art. 94 n.º 2 (vigor 2017-05-03); LO 1/2001 [anexo] art. 229 n.º 1;
LO 1/2001 [anexo] art. 231. The Tribunal Constitucional decides within 24 hours of the appeal. -/
def proofAppealDecisionInTime (T : Tribunal) (recurso acordao : Momento) : Prop :=
  atoNasHoras T recurso 24 acordao = true

/-- Source: LO 1/2001 [anexo] art. 94 n.º 3 (vigor 2017-05-03). Printing may start at once when the complaint stage and, if there was a
complaint, the appeal stage are over (period elapsed without filing, or filed and decided), whatever the admission state of the lists. -/
def printingMayStart (complaintPeriodOver complaintFiled complaintDecided
    appealPeriodOver appealFiled appealDecided : Bool) : Bool :=
  let complaintSettled := complaintPeriodOver && (!complaintFiled || complaintDecided)
  let appealSettled := appealPeriodOver && (!appealFiled || appealDecided)
  complaintSettled && (!complaintFiled || appealSettled)

/-- Printing cannot start while a complaint was filed and not yet decided. -/
theorem no_print_before_decision (a b c d : Bool) :
    printingMayStart a true false b c d = false := by
  simp [printingMayStart]

/-- With no complaint at all, printing may start as soon as the complaint period is over. -/
theorem print_after_quiet_period (a b c d : Bool) :
    printingMayStart true false a b c d = true := by
  simp [printingMayStart]

/-- The three days of display are over by the 30th day before the election. -/
theorem display_ends_by_day_30 (start e : Nat) (h : proofsDisplayOk start 3 e) : start + 3 + 30 ≤ e + 0 := by
  unfold proofsDisplayOk atLeastBefore at h; omega

/-! ## Art. 95 -/

/-- Source: LO 1/2001 [anexo] art. 95 n.º 1 (vigor 1900-01-01). Ballots sent to a polling station: at least the number of its electors
plus 10 %, exactly (`10·ballots ≥ 11·electors`). -/
def ballotsSufficient (ballots electors : Nat) : Prop := 11 * electors ≤ 10 * ballots

instance (b e : Nat) : Decidable (ballotsSufficient b e) := by unfold ballotsSufficient; infer_instance

/-- Source: LO 1/2001 [anexo] art. 95 n.º 2 (vigor 1900-01-01). Unused or spoiled ballots are returned on the day after the election. -/
def ballotReturnDay (electionDay : Nat) : Nat := electionDay + 1

/-- Source: LO 1/2001 [anexo] art. 95 n.º 2 (vigor 1900-01-01). Return is in time only on that day (the statute fixes one day, not a deadline). -/
def ballotReturnOk (day electionDay : Nat) : Prop := day = ballotReturnDay electionDay

/-- Ballots equal to the number of electors are never enough when there is at least one elector. -/
theorem ballots_equal_electors_insufficient (n : Nat) (h : 0 < n) : ¬ ballotsSufficient n n := by
  unfold ballotsSufficient; omega

/-! ## Art. 102 -/

/-- Source: LO 1/2001 [anexo] art. 102 n.º 1 (vigor 1900-01-01). Nobody can be compelled to reveal how they voted. -/
def mayBeCompelledToReveal : Bool := false

/-- Source: LO 1/2001 [anexo] art. 102 n.º 2 (vigor 1900-01-01). Revealing how one voted (or will vote) is forbidden inside the polling
station and outside it up to 50 m (inclusive). -/
def revealForbidden (insideStation : Bool) (distanceMetres : Nat) : Bool :=
  insideStation || decide (distanceMetres ≤ 50)

/-- Source: LO 1/2001 [anexo] art. 102 n.º 3 (vigor 1900-01-01). Asking someone about their vote is forbidden for every entity, except to
collect non-identifiable statistical data under art. 126 n.º 2. -/
def askingAboutVoteAllowed (statisticalNonIdentifiable : Bool) : Bool := statisticalNonIdentifiable

/-! ## Art. 105 -/

/-- Source: LO 1/2001 [anexo] art. 105 n.º 1 (vigor 2021-06-05). Early votes are discharged in the registers between 7h30 and 8h, once
the table is constituted. -/
def earlyDischargeTimeOk (tableConstituted : Bool) (minuteOfDay : Nat) : Prop :=
  tableConstituted = true ∧ 450 ≤ minuteOfDay ∧ minuteOfDay ≤ 480

/-- Source: LO 1/2001 [anexo] art. 105 n.º 2 (vigor 2021-06-05). The polling station opens at 8h on election day. -/
def openingMinute : Nat := 480

/-! ## Art. 106 -/

/-- Source: LO 1/2001 [anexo] art. 106 (vigor 1900-01-01). The polling station cannot open if the table cannot be constituted, or in the
parish there was serious public disorder or serious calamity on election day or in the three days before. -/
def cannotOpen (tableImpossible : Bool) (daysSinceDisorder : Option Nat) (daysSinceCalamity : Option Nat) : Bool :=
  tableImpossible
  || (match daysSinceDisorder with | some k => decide (k ≤ 3) | none => false)
  || (match daysSinceCalamity with | some k => decide (k ≤ 3) | none => false)

/-! ## Art. 107 -/

/-- Source: LO 1/2001 [anexo] art. 107 n.º 1-2 (vigor 1900-01-01). A remediable irregularity is cured by the table; if it cannot be
cured within two hours after the opening (`remedyMinutes` after opening, `none` = never) the station is declared closed. -/
def closedForIrregularity (remedyMinutes : Option Nat) : Bool :=
  match remedyMinutes with
  | some m => decide (120 < m)
  | none => true

/-! ## Art. 109 -/

/-- Source: LO 1/2001 [anexo] art. 109 n.º 1 (vigor 1900-01-01). Operations must be interrupted on serious disorder affecting the genuineness
of the vote, on the disturbances of art. 124 n.º 2-3, or on serious calamity in the parish. -/
def mustInterrupt (seriousDisorderAffectingVote disturbanceArt124 seriousCalamity : Bool) : Bool :=
  seriousDisorderAffectingVote || disturbanceArt124 || seriousCalamity

/-- Source: LO 1/2001 [anexo] art. 109 n.º 1-4 (vigor 1900-01-01). The vote is null if an interruption was required but not made (n.º 1);
if an interruption lasted more than three hours (n.º 3, station closed); or if operations did not resume until normal closing, unless all
registered voters had already voted (n.º 4). `interruptionMinutes = none` means no interruption occurred. -/
def votingNull (required : Bool) (interruptionMinutes : Option Nat) (resumedBeforeClosing allRegisteredVoted : Bool) : Bool :=
  match interruptionMinutes with
  | none => required
  | some m => decide (180 < m) || (!resumedBeforeClosing && !allRegisteredVoted)

/-- Source: LO 1/2001 [anexo] art. 109 n.º 2 (vigor 1900-01-01). Operations resume only once the president verifies conditions to continue. -/
def mayResume (presidentVerifiedConditions : Bool) : Bool := presidentVerifiedConditions

/-- An interruption of exactly three hours does not annul the vote by itself (strictly more than three hours is required). -/
theorem three_hours_exact_not_null : votingNull false (some 180) true false = false := by decide

/-! ## Art. 110 -/

/-- Source: LO 1/2001 [anexo] art. 110 n.º 1-2 (vigor 1900-01-01). Admission of voters until 19h (inclusive); after that hour only voters
already present in the station may vote. -/
def mayVote (minuteOfDay : Nat) (presentInStationAt19h : Bool) : Bool :=
  decide (minuteOfDay ≤ 1140) || presentInStationAt19h

/-- Source: LO 1/2001 [anexo] art. 110 n.º 3 (vigor 1900-01-01). The president closes the vote when all registered voters have voted or,
after 19h, when all voters present have voted. -/
def voteClosed (minuteOfDay : Nat) (allRegisteredVoted allPresentVoted : Bool) : Bool :=
  allRegisteredVoted || (decide (1140 < minuteOfDay) && allPresentVoted)

/-! ## Art. 111 -/

/-- Source: LO 1/2001 [anexo] art. 111 n.º 1 (vigor 2011-12-01). In the cases of art. 106, 107 n.º 2 and 109 n.º 3-4 the vote is held on the
7th day after the election. -/
def rescheduledVoteDay (electionDay : Nat) : Nat := electionDay + 7

/-- Source: LO 1/2001 [anexo] art. 111 n.º 2-3 (vigor 2011-12-01). The mayor may postpone to a day up to the 14th after the election, only
when the cause is serious calamity, and only once (`timesPostponedBefore = 0`). -/
def postponementOk (electionDay newDay : Nat) (calamity : Bool) (timesPostponedBefore : Nat) : Prop :=
  calamity = true ∧ electionDay < newDay ∧ newDay ≤ electionDay + 14 ∧ timesPostponedBefore = 0

/-- Source: LO 1/2001 [anexo] art. 111 n.º 4 (vigor 2011-12-01). In the rescheduled vote the mayor may appoint table members. -/
def mayorMayAppointMembers : Bool := true

/-- A calamity postponement may be to any day up to the 14th, and so is later than the default 7th day only for days 8..14; both
bounds are compatible. -/
theorem postponement_window (e : Nat) : ∃ d, postponementOk e d true 0 ∧ rescheduledVoteDay e < d := by
  refine ⟨e + 8, ?_, ?_⟩ <;> simp [postponementOk, rescheduledVoteDay] <;> omega

/-! ## Art. 112 -/

/-- Source: LO 1/2001 [anexo] art. 112 n.º 1 (vigor 2021-06-05). Early votes are opened and put in the ballot box at 7h30, once the table is constituted. -/
def earlyVotesOpenable (tableConstituted : Bool) (minuteOfDay : Nat) : Prop :=
  tableConstituted = true ∧ 450 ≤ minuteOfDay

/-- Source: LO 1/2001 [anexo] art. 112 n.º 2-3 (vigor 2021-06-05). The white envelope is put in the ballot box only after the voter was found
registered and discharged in the register. -/
def whiteEnvelopeIntoUrn (registered discharged : Bool) : Bool := registered && discharged

/-- Art. 105 n.º 1 and art. 112 n.º 1 agree: the opening of early votes can start exactly at the start of the discharge window. -/
theorem early_votes_window_consistent (m : Nat) :
    earlyVotesOpenable true m ↔ (earlyDischargeTimeOk true m ∨ 480 < m) := by
  unfold earlyVotesOpenable earlyDischargeTimeOk; simp only [true_and]; omega

/-! ## Art. 118 -/

/-- Source: LO 1/2001 [anexo] art. 118 n.º 1 (vigor 2010-12-20). A voter in the situations a), b), c), d) or g) of art. 117 n.º 1 may
declare to the mayor of their municipality, between the 10th and 5th day before the election (inclusive), that they wish to vote early. -/
def earlyVoteRequestOk (a b c d g : Bool) (requestDay electionDay : Nat) : Prop :=
  (a || b || c || d || g) = true ∧ betweenBefore requestDay electionDay 10 5

/-- Source: LO 1/2001 [anexo] art. 118 n.º 9 (vigor 2010-12-20). The blue envelope is posted to the polling station by the 4th day before the election. -/
def blueEnvelopePostedInTime (postedDay electionDay : Nat) : Prop := atLeastBefore postedDay electionDay 4

/-- Source: LO 1/2001 [anexo] art. 118 n.º 10 (vigor 2010-12-20). The parish board passes the votes to the table president by the time of art. 105
n.º 1, read as no later than 8h (480 minutes). -/
def parishDeliveryInTime (minuteOfDay : Nat) : Prop := minuteOfDay ≤ 480

/-- The request window and the posting deadline do not conflict: a request on the last day (5th before) leaves a day for posting before the 4th. -/
theorem request_then_post_possible (e : Nat) (h : 5 ≤ e) :
    ∃ r p, earlyVoteRequestOk true false false false false r e ∧ blueEnvelopePostedInTime p e ∧ r ≤ p := by
  refine ⟨e - 5, e - 5, ?_, ?_, Nat.le_refl _⟩ <;> simp [earlyVoteRequestOk, betweenBefore, blueEnvelopePostedInTime, atLeastBefore] <;> omega

/-! ## Art. 119 -/

/-- Source: LO 1/2001 [anexo] art. 119 n.º 1 (vigor 2010-12-20). Hospitalised voters and prisoners (art. 117 n.º 1 e), f)) request the
documentation by the 20th day before the election. -/
def institutionalRequestInTime (eligibleEF : Bool) (requestDay electionDay : Nat) : Prop :=
  eligibleEF = true ∧ atLeastBefore requestDay electionDay 20

/-- Source: LO 1/2001 [anexo] art. 119 n.º 2 (vigor 2010-12-20). The mayor sends the documentation and the nominal lists by the 17th day before. -/
def mayorSendsInTime (sentDay electionDay : Nat) : Prop := atLeastBefore sentDay electionDay 17

/-- Source: LO 1/2001 [anexo] art. 119 n.º 3 (vigor 2010-12-20). The mayor of the institution's municipality notifies the lists by the 16th day before. -/
def listsNotifiedInTime (notifiedDay electionDay : Nat) : Prop := atLeastBefore notifiedDay electionDay 16

/-- Source: LO 1/2001 [anexo] art. 119 n.º 4 (vigor 2010-12-20). Delegates are named to the mayor by the 14th day before. -/
def delegatesNamedInTime (namedDay electionDay : Nat) : Prop := atLeastBefore namedDay electionDay 14

/-- Source: LO 1/2001 [anexo] art. 119 n.º 5-6 (vigor 2010-12-20). The mayor, or exceptionally the deputy mayor or a credentialed councillor,
visits the institution between the 13th and 10th day before the election (inclusive). -/
def institutionVisitOk (visitDay electionDay : Nat) (byMayorOrDeputyOrCouncillor : Bool) : Prop :=
  betweenBefore visitDay electionDay 13 10 ∧ byMayorOrDeputyOrCouncillor = true

/-- Source: LO 1/2001 [anexo] art. 119 n.º 7 (vigor 2010-12-20). The parish board forwards the votes by the time of art. 105 n.º 1 (read as by 8h). -/
def institutionalParishDeliveryInTime (minuteOfDay : Nat) : Prop := minuteOfDay ≤ 480

/-- The chain of deadlines of art. 119 is strictly ordered, and the visit window ends on the 10th day, which is the first day of the
ordinary early-vote window of art. 118 n.º 1: the two windows share day -10. -/
theorem art119_chain : 10 < 13 ∧ 13 < 14 ∧ 14 < 16 ∧ 16 < 17 ∧ 17 < 20 := by decide

theorem windows_share_day_minus_10 (e : Nat) (h : 10 ≤ e) :
    betweenBefore (e - 10) e 13 10 ∧ betweenBefore (e - 10) e 10 5 := by
  simp [betweenBefore]; omega

/-! ## Art. 121 -/

/-- Source: LO 1/2001 [anexo] art. 121 n.º 4 (vigor 1900-01-01). A table decision passes by absolute majority of the members present
(more than half in favour), the president's casting vote deciding a tie; decisions must give reasons. -/
def tableDecisionPasses (present inFavour : Nat) (presidentInFavour reasoned : Bool) : Prop :=
  reasoned = true ∧ (present < 2 * inFavour ∨ (present = 2 * inFavour ∧ presidentInFavour = true))

/-- With an odd number of members present the casting vote never matters. -/
theorem casting_vote_irrelevant_odd (present inFavour : Nat) (hodd : present % 2 = 1) :
    (present = 2 * inFavour) → False := by omega

/-! ## Art. 123 -/

/-- Source: LO 1/2001 [anexo] art. 123 n.º 1-2 (vigor 1900-01-01). Propaganda (including displaying symbols, acronyms, badges or stickers of any list) is
forbidden in polling station buildings and up to 50 m (inclusive). -/
def propagandaForbidden (inBuilding : Bool) (distanceMetres : Nat) (isPropagandaOrListSymbol : Bool) : Bool :=
  isPropagandaOrListSymbol && (inBuilding || decide (distanceMetres ≤ 50))

/-! ## Art. 126 -/

/-- Source: LO 1/2001 [anexo] art. 126 n.º 1 (vigor 1900-01-01). Media staff in or within 50 m of the station may not obtain images or reporting
material that could compromise secrecy, nor disturb the vote. -/
def mediaConductAllowed (insideOrWithin50m : Bool) (compromisesSecrecy disturbs : Bool) : Bool :=
  !(insideOrWithin50m && compromisesSecrecy) && !disturbs

/-- Source: LO 1/2001 [anexo] art. 126 n.º 2 (vigor 1900-01-01). Voters may be questioned in polls only at a distance not less than 50 m
(`"distância inferior à referida"` is strict), with procedures safeguarding secrecy. -/
def pollQuestioningAllowed (distanceMetres : Nat) (safeguardsSecrecy : Bool) : Bool :=
  decide (50 ≤ distanceMetres) && safeguardsSecrecy

/-- At exactly 50 m art. 102 n.º 2 still forbids revealing one's vote, while art. 126 n.º 2 allows a safeguarded poll to ask. -/
theorem exact_50m_boundary :
    revealForbidden false 50 = true ∧ pollQuestioningAllowed 50 true = true := by decide

/-! ## Art. 141 -/

/-- Source: LO 1/2001 [anexo] art. 141 n.º 2 (vigor 2011-12-01). Maximum number of counting assemblies: 4 in Lisbon, 2 in other municipalities with more
than 200 000 electors, otherwise 1. -/
def maxCountingAssemblies (isLisbon : Bool) (electors : Nat) : Nat :=
  if isLisbon then 4 else if 200000 < electors then 2 else 1

/-- Source: LO 1/2001 [anexo] art. 141 n.º 3 (vigor 2011-12-01). The director-general of Internal Administration decides the split by the 14th day before the election. -/
def splitDecisionInTime (decisionDay electionDay : Nat) : Prop := atLeastBefore decisionDay electionDay 14

/-- A municipality with exactly 200 000 electors (other than Lisbon) may not split. -/
theorem no_split_at_200000 : maxCountingAssemblies false 200000 = 1 := by decide

/-! ## Art. 147 -/

/-- Source: LO 1/2001 [anexo] art. 147 n.º 1 (vigor 1900-01-01). The general counting assembly starts at 9h of the 2nd day after the election. -/
def countingStart (electionDay : Nat) : Nat × Nat := (electionDay + 2, 540)

/-- Source: LO 1/2001 [anexo] art. 147 n.º 2 (vigor 1900-01-01). After a postponement or nullity the assembly meets on the day after the vote, or
after the recognition that it could not take place, to complete the count. -/
def completionMeetingDay (voteOrRecognitionDay : Nat) : Nat := voteOrRecognitionDay + 1

/-! ## Art. 148 -/

/-- Source: LO 1/2001 [anexo] art. 148 n.º 2, art. 229 n.º 1 (vigor 1900-01-01). If the data of some
polling station are missing, counting starts with what was received and the president calls a new
meeting within the next 48 hours. -/
def newMeetingInTime (hoursAfterFirst : Nat) : Prop := hoursAfterFirst ≤ 48

/-! ## Art. 150 -/

/-- Source: LO 1/2001 [anexo] art. 150 (vigor 1900-01-01). Results are proclaimed by the 4th day
after the vote, and not on the day of the vote or before: the counting assembly first meets on a
later day (art. 147). -/
def proclamationInTime (proclamationDay voteDay : Nat) : Prop :=
  voteDay < proclamationDay ∧ proclamationDay ≤ voteDay + 4

/-- Counting starts on day +2 and proclamation is due by day +4: at most two days remain after the start. -/
theorem proclamation_window (e : Nat) : (countingStart e).1 + 2 = e + 4 := by simp [countingStart]

/-! ## Art. 154 -/

/-- Source: LO 1/2001 [anexo] art. 154, art. 229 n.º 1 (vigor 1900-01-01). The CNE publishes the
official national map within 30 consecutive days of receiving the records of all counting
assemblies, and not before it has them all. -/
def nationalMapInTime (publicationDay lastRecordsReceivedDay : Nat) : Prop :=
  lastRecordsReceivedDay ≤ publicationDay ∧ publicationDay ≤ lastRecordsReceivedDay + 30

/-! ## Art. 159 -/

/-- Source: LO 1/2001 [anexo] art. 159 n.º 2 (vigor 1900-01-01). For counting assemblies in an autonomous region the appeal may be filed and
argued by telegraph, telex or fax up to the day before the Constitutional Court's deadline to decide. -/
def remoteFilingInTime (filingDay courtDecisionDeadlineDay : Nat) (assemblyInAutonomousRegion : Bool) : Prop :=
  assemblyInAutonomousRegion = true ∧ filingDay + 1 ≤ courtDecisionDeadlineDay

/-- Source: LO 1/2001 [anexo] art. 159 n.º 3, art. 229 n.ºs 1, 2 (vigor 1900-01-01), art. 231
(vigor 2017-05-03). Representatives are notified at once and answer within one day. -/
def answerInTime (T : Tribunal) (notificacao : Nat) (resposta : Momento) : Prop :=
  atoNoPrazo T notificacao 1 resposta = true

/-- Source: LO 1/2001 [anexo] art. 159 n.º 4, art. 229 n.ºs 1, 2 (vigor 1900-01-01), art. 231
(vigor 2017-05-03). The Tribunal Constitucional decides definitively in plenary within two days
after the end of the answer period (`termoResposta`). -/
def courtDecisionInTime (T : Tribunal) (termoResposta : Nat) (acordao : Momento)
    (inPlenary : Bool) : Prop :=
  atoNoPrazo T termoResposta 2 acordao = true ∧ inPlenary = true

/-- When the end of the answer moves, the end for the decision, counted from it, never comes earlier
than the three days counted straight from the notification. -/
theorem termo_acordao_ge (T : Tribunal) (notificacao : Nat) :
    termoPrazo T notificacao 3 ≤ termoPrazo T (termoPrazo T notificacao 1) 2 := by
  apply roll_mono
  have := Law.Prazos.roll_ge T.aberto (notificacao + 1)
  simp only [termoPrazo]
  omega

/-! ## Art. 164 -/

/-- Source: LO 1/2001 [anexo] art. 164 (vigor 1900-01-01). The accessory penalty of suspension of political rights lasts from 6 months to 5 years. -/
def accessorySuspensionOk (months : Nat) : Prop := 6 ≤ months ∧ months ≤ 60

/-! ## Art. 168 -/

/-- A sanction: prison in months, or a fine in days. -/
inductive Sanction
  | prison (months : Nat)
  | fine (days : Nat)

/-- Source: LO 1/2001 [anexo] art. 168 (vigor 1900-01-01). Someone without passive electoral capacity who knowingly accepts a candidacy is punished
with prison up to 1 year or a fine up to 120 days. -/
def ineligibleCandidatePenaltyOk (hasPassiveCapacity knowingly : Bool) (s : Sanction) : Prop :=
  hasPassiveCapacity = false ∧ knowingly = true ∧
    match s with
    | .prison m => m ≤ 12
    | .fine d => d ≤ 120

end Law.Acts.LO_1_2001.P033
