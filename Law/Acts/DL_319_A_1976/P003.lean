import Law.Common

/-!
# Decreto-Lei n.º 319-A/76 (decreto), batch 003 — presidential election law: second round, appeal, crimes, antenna

## Formalized
* art. 113.º-A: timetable between the first vote and the provisional list of second-round candidates (results the
  day after the vote; edital by 18 h on the third day after the vote; lot drawn the same day after the edital).
* art. 115.º: appeal to the Tribunal Constitucional (day after the edital, telegraphic filing for the autonomous
  regions and Macau, one-day answer, decision within two days after the answer period).
* arts. 118.º, 119.º, 120.º, 121.º, 124.º–138.º: electoral crimes, each as a function from the facts of the offence to
  the penalty frame (`Option Sanction`; `none` = the article does not apply).
* art. 123.º: coima frames for radio / television stations, competent authority.
* arts. 123.º-A, 123.º-B: suspension of the right of antenna (grounds, graduation, who requests, 24 h and one-day
  deadlines).

## Modelling choices and readings
* Days are `Nat` day numbers (only differences matter); times of day are minutes after midnight.
* Penalties: prison in months, fines in escudos (the consolidated text never converted them). "prisão maior de dois a
  oito anos" is 24..96 months. "prisão até X" states only the maximum; the minimum is not in the text and is encoded
  as 0 (the general Penal Code floor is not imported). Where the statute says "prisão ... e multa" both are
  cumulative; `Sanction.admits` therefore requires both to be within their frames. A sanction with no prison (or no
  fine) component admits only 0 months (or 0 escudos).
* Facts the text leaves as conduct descriptions are named `Bool` inputs (e.g. `sendoCandidatoIneleg`). Dolo vs
  negligence is the input `Fault`.
* art. 115 n.º 1 "é interposto no dia seguinte": read literally as exactly the day after the afixação.
  n.º 3 "imediatamente" is the free parameter `notifDay` (not before the appeal day). n.º 4 "nos dois dias seguintes
  ao termo do prazo": decision on day `end+1` or `end+2`.
* art. 123.º-B n.º 4: "no prazo de um dia" has no stated start; modelled as 24 h from the parameter `start`.
* art. 129.º: when the facts of both n.º 1 (day of the election or the day before) and n.º 2 (election day, in or
  within 500 m of the polling station) hold, n.º 2, the specific rule, is applied.
* art. 123.º-A n.º 2: the choice of length "consoante a gravidade ... e o grau de frequência" is judgment; only the
  legal bounds (1 day to the remaining campaign days) are encoded.

## Theorems
* `edital_then_lot_by_third_day`, `decision_latest_day`, `decision_window_nonempty`, `antenna_no_suspension_when_campaign_over`,
  `antenna_only_mp_files`, `coima_tv_double_radio`, `art129_n2_prevails`, `art119_negligence_lighter`.

## Findings
None.

## Left out
* Cross-referenced duties (arts. 13.º n.º 2, 47.º, 49.º, 50.º, 52.º–55.º, 60.º, 66.º–70.º) are not restated here:
  the corresponding conduct is a `Bool` input. Escudo-to-euro conversion is not applied.
-/

namespace Law.Acts.DL_319_A_1976.P003

/-- A penalty frame: optional prison range in months (min, max) and optional fine range in escudos (min, max). -/
structure Sanction where
  prison : Option (Nat × Nat)
  fine : Option (Nat × Nat)
  deriving DecidableEq, Repr

/-- A concrete penalty (months of prison, escudos of fine) lies in the frame; an absent component admits only 0. -/
def Sanction.admits (s : Sanction) (months fine : Nat) : Bool :=
  (match s.prison with
    | none => months == 0
    | some (a, b) => a ≤ months && months ≤ b) &&
  (match s.fine with
    | none => fine == 0
    | some (a, b) => a ≤ fine && fine ≤ b)

/-- "prisão maior de dois a oito anos". -/
def prisaoMaior : Option (Nat × Nat) := some (24, 96)

/-- Degree of fault of the agent. -/
inductive Fault | intent | negligence | none
  deriving DecidableEq, Repr

/-! ### Art. 113.º-A -/

/-- Source: DL 319-A/1976 [decreto] art. 113-A n.º 1 (vigor 2018-08-18). The provisional results are handed to the president of the Tribunal Constitucional on the day after the first vote. -/
def resultsHandoverDay (firstVote : Nat) : Nat := firstVote + 1

/-- Source: DL 319-A/1976 [decreto] art. 113-A n.º 2 (vigor 2018-08-18). The edital listing the provisionally admitted candidates is on time iff issued after the handover and by 18 h of the third day after the vote. -/
def editalOnTime (firstVote editalDay editalMinute : Nat) : Prop :=
  resultsHandoverDay firstVote ≤ editalDay ∧ editalDay ≤ firstVote + 3 ∧
    (editalDay = firstVote + 3 → editalMinute ≤ 18 * 60)

/-- Source: DL 319-A/1976 [decreto] art. 113-A n.º 3 (vigor 2018-08-18). The lot fixing the ballot order is drawn the same day as the edital and after its publication. -/
def lotOk (editalDay editalMinute lotDay lotMinute : Nat) : Prop :=
  lotDay = editalDay ∧ editalMinute ≤ lotMinute

theorem edital_then_lot_by_third_day (v ed em ld lm : Nat)
    (h : editalOnTime v ed em) (l : lotOk ed em ld lm) : ld ≤ v + 3 := by
  unfold editalOnTime at h; unfold lotOk at l; omega

/-! ### Art. 115.º -/

/-- Autonomous regions and Macau (the cases of art. 115 n.º 2). -/
inductive Area | continente | acores | madeira | macau
  deriving DecidableEq, Repr

/-- Source: DL 319-A/1976 [decreto] art. 115 n.º 1 (vigor 2011-12-01). The appeal is filed on the day after the posting of the editais of the district and general counts. -/
def appealDay (afixacao : Nat) : Nat := afixacao + 1

/-- Source: DL 319-A/1976 [decreto] art. 115 n.º 2 (vigor 2011-12-01). Telegraph/telex filing and grounds are allowed only for appeals concerning the autonomous regions and Macau (proof is sent later). -/
def telegraphicFilingAllowed (a : Area) : Bool := a != Area.continente

/-- Source: DL 319-A/1976 [decreto] art. 115 n.º 3 (vigor 2011-12-01). The candidates' proxies are notified immediately (on `notifDay`, not before the appeal) and may answer within one day. -/
def answerDeadline (notifDay : Nat) : Nat := notifDay + 1

/-- Source: DL 319-A/1976 [decreto] art. 115 n.º 4 (vigor 2011-12-01). The Court in plenary decides on one of the two days after the answer period ends. -/
def decisionOnTime (notifDay decisionDay : Nat) : Prop :=
  answerDeadline notifDay < decisionDay ∧ decisionDay ≤ answerDeadline notifDay + 2

/-- The decision falls at most three days after the notification (one day to answer plus two to decide). -/
theorem decision_latest_day (notif d : Nat)
    (hd : decisionOnTime notif d) : d ≤ notif + 3 := by
  unfold decisionOnTime answerDeadline at hd; omega

theorem decision_window_nonempty (notif : Nat) : ∃ d, decisionOnTime notif d :=
  ⟨notif + 2, by unfold decisionOnTime answerDeadline; omega⟩

/-! ### Crimes -/

/-- Source: DL 319-A/1976 [decreto] art. 118 (vigor 1900-01-01). Whoever without passive electoral capacity wilfully accepts a candidacy: prison 2 to 8 years. -/
def art118 (semCapacidadePassiva aceitouCandidatura dolo : Bool) : Option Sanction :=
  if semCapacidadePassiva && aceitouCandidatura && dolo then some ⟨prisaoMaior, none⟩ else none

/-- Source: DL 319-A/1976 [decreto] art. 119 n.º 1 e 2 (vigor 1900-01-01). Violation of art. 13 n.º 2 (more than one candidacy subscribed): wilfully, prison 2 to 8 years; by mere negligence, prison up to one year. -/
def art119 (violouArt13n2 : Bool) (f : Fault) : Option Sanction :=
  if violouArt13n2 then
    match f with
    | .intent => some ⟨prisaoMaior, none⟩
    | .negligence => some ⟨some (0, 12), none⟩
    | .none => none
  else none

/-- Negligence under n.º 2 (max 12 months) is always below the minimum of the wilful frame of n.º 1 (24 months). -/
theorem art119_negligence_lighter :
    ∀ m, (⟨some (0, 12), none⟩ : Sanction).admits m 0 = true → (⟨prisaoMaior, none⟩ : Sanction).admits m 0 = false := by
  intro m h
  simp [Sanction.admits, prisaoMaior] at h ⊢
  omega

/-- Source: DL 319-A/1976 [decreto] art. 120 (vigor 1900-01-01). Citizens covered by art. 47 who breach the duties of neutrality and impartiality: prison up to 2 years. -/
def art120 (abrangidoArt47 violouDeveres : Bool) : Option Sanction :=
  if abrangidoArt47 && violouDeveres then some ⟨some (0, 24), none⟩ else none

/-- Source: DL 319-A/1976 [decreto] art. 121 (vigor 1900-01-01). During the campaign, using a candidate's name or a candidacy's symbol to harm or insult: prison up to 1 year and fine 1000$00 to 5000$00. -/
def art121 (duranteCampanha usouNomeOuSimbolo intuitoPrejudicarOuInjuriar : Bool) : Option Sanction :=
  if duranteCampanha && usouNomeOuSimbolo && intuitoPrejudicarOuInjuriar
  then some ⟨some (0, 12), some (1000, 5000)⟩ else none

/-- Stations covered by art. 123. -/
inductive Station | radio | television
  deriving DecidableEq, Repr

/-- Source: DL 319-A/1976 [decreto] art. 123 n.º 1 (vigor 1995-08-23). Breach of the duties of arts. 52 and 53 is a contra-ordenação: coima 750000$00 to 2500000$00 for radio, 1500000$00 to 5000000$00 for television (per infraction). -/
def coimaFrame (s : Station) : Nat × Nat :=
  match s with
  | .radio => (750000, 2500000)
  | .television => (1500000, 5000000)

/-- Source: DL 319-A/1976 [decreto] art. 123 n.º 1 (vigor 1995-08-23). Whether a station's breach of arts. 52/53 (input) yields a coima frame. -/
def art123Coima (s : Station) (violouArt52ou53 : Bool) : Option (Nat × Nat) :=
  if violouArt52ou53 then some (coimaFrame s) else none

/-- Authorities mentioned in arts. 123 and 123-B. -/
inductive Authority | cne | ministerioPublico | tribunalConstitucional | outraCandidatura
  deriving DecidableEq, Repr

/-- Source: DL 319-A/1976 [decreto] art. 123 n.º 2 (vigor 1995-08-23). The Comissão Nacional de Eleições applies the coimas of n.º 1. -/
def coimaAuthority : Authority := Authority.cne

theorem coima_tv_double_radio :
    (coimaFrame .television).1 = 2 * (coimaFrame .radio).1 ∧
    (coimaFrame .television).2 = 2 * (coimaFrame .radio).2 := by decide

/-! ### Right of antenna -/

/-- Source: DL 319-A/1976 [decreto] art. 123-A n.º 1 (vigor 1995-04-27). A candidacy's antenna is suspended if it uses defamatory/injurious/anti-democratic/inciting expressions or images (a), or does commercial advertising (b). -/
def antennaSuspensionGround (expressaoIlicita publicidadeComercial : Bool) : Bool :=
  expressaoIlicita || publicidadeComercial

/-- Source: DL 319-A/1976 [decreto] art. 123-A n.º 2 (vigor 1995-04-27). The suspension lasts from one day up to the days of campaign still to run. -/
def suspensionDaysValid (days remainingCampaignDays : Nat) : Prop :=
  1 ≤ days ∧ days ≤ remainingCampaignDays

/-- Source: DL 319-A/1976 [decreto] art. 123-A n.º 2 (vigor 1995-04-27). A suspension covers all radio and television stations, even if the fact occurred on only one. -/
def suspensionCovers (_stationOfFact _station : Station) : Bool := true

/-- Source: DL 319-A/1976 [decreto] art. 123-A n.º 3 (vigor 1995-04-27). Suspension does not exclude civil or criminal liability. -/
def suspensionExcludesLiability : Bool := false

theorem antenna_no_suspension_when_campaign_over (d : Nat) : ¬ suspensionDaysValid d 0 := by
  unfold suspensionDaysValid; omega

/-- Source: DL 319-A/1976 [decreto] art. 123-B n.º 1 (vigor 1995-04-27). Only the Ministério Público requests the suspension to the Tribunal Constitucional (on its own initiative or at the request of the CNE or another candidacy). -/
def mayFileSuspension (a : Authority) : Bool := a == Authority.ministerioPublico

theorem antenna_only_mp_files (a : Authority) : mayFileSuspension a = true ↔ a = Authority.ministerioPublico := by
  cases a <;> decide

/-- Source: DL 319-A/1976 [decreto] art. 123-B n.º 2 (vigor 1995-04-27). The candidacy is notified by telegraph at once and may contest within 24 hours. -/
def contestationDeadlineHours (notifHour : Nat) : Nat := notifHour + 24

/-- Source: DL 319-A/1976 [decreto] art. 123-B n.º 4 (vigor 1995-04-27). The Tribunal Constitucional decides within one day (24 h from `start`). -/
def suspensionDecisionDeadlineHours (start : Nat) : Nat := start + 24

/-! ### Crimes of arts. 124 to 138 -/

/-- Source: DL 319-A/1976 [decreto] art. 124 (vigor 1900-01-01). Preventing a meeting, rally, march or parade of electoral propaganda from being held or continued: prison 6 months to 1 year and fine 1000$00 to 10000$00. -/
def art124 (impediuReuniaoOuDesfile : Bool) : Option Sanction :=
  if impediuReuniaoOuDesfile then some ⟨some (6, 12), some (1000, 10000)⟩ else none

/-- Source: DL 319-A/1976 [decreto] art. 125 (vigor 1900-01-01). Promoting a meeting, rally, march or parade in breach of art. 49: prison up to 6 months. -/
def art125 (promoveContraArt49 : Bool) : Option Sanction :=
  if promoveContraArt49 then some ⟨some (0, 6), none⟩ else none

/-- Source: DL 319-A/1976 [decreto] art. 126 (vigor 1900-01-01). Owner or operator of a theatre/hall who breaches arts. 55 n.º 1 or 60: prison up to 6 months and fine 10000$00 to 50000$00. -/
def art126 (proprietarioOuExplorador incumpriuArt55n1ou60 : Bool) : Option Sanction :=
  if proprietarioOuExplorador && incumpriuArt55n1ou60 then some ⟨some (0, 6), some (10000, 50000)⟩ else none

/-- Source: DL 319-A/1976 [decreto] art. 127 n.º 1 e 2 (vigor 1900-01-01). Stealing, destroying, tearing, defacing, making illegible or covering electoral propaganda material that is posted: prison up to 6 months and fine 1000$00 to 10000$00; not punished if it was posted on the agent's own house or establishment without his knowledge, or contains clearly outdated matter. -/
def art127 (danificouMaterialAfixado afixadoNaPropriaCasaSemConhecimento materiaFrancamenteDesactualizada : Bool) :
    Option Sanction :=
  if danificouMaterialAfixado && !afixadoNaPropriaCasaSemConhecimento && !materiaFrancamenteDesactualizada
  then some ⟨some (0, 6), some (1000, 10000)⟩ else none

/-- Source: DL 319-A/1976 [decreto] art. 128 (vigor 1900-01-01). A postal employee who diverts, retains or fails to deliver circulars, posters or papers of electoral propaganda: prison up to 2 years and fine 500$00 to 5000$00. -/
def art128 (empregadoCorreios desencaminhouRetevOuNaoEntregou : Bool) : Option Sanction :=
  if empregadoCorreios && desencaminhouRetevOuNaoEntregou then some ⟨some (0, 24), some (500, 5000)⟩ else none

/-- Source: DL 319-A/1976 [decreto] art. 129 n.º 1 e 2 (vigor 1900-01-01). Propaganda on election day or the day before (`daysBeforeElection` 0 or 1): prison up to 6 months and fine 500$00 to 5000$00; on election day in the polling stations or within 500 m: prison up to 6 months and fine 1000$00 to 10000$00 (n.º 2 applied when both hold). -/
def art129 (fezPropaganda : Bool) (daysBeforeElection : Nat) (naAssembleiaOuAte500m : Bool) : Option Sanction :=
  if !fezPropaganda then none
  else if daysBeforeElection = 0 && naAssembleiaOuAte500m then some ⟨some (0, 6), some (1000, 10000)⟩
  else if daysBeforeElection ≤ 1 then some ⟨some (0, 6), some (500, 5000)⟩
  else none

theorem art129_n2_prevails :
    art129 true 0 true = some ⟨some (0, 6), some (1000, 10000)⟩ ∧
    art129 true 0 false = some ⟨some (0, 6), some (500, 5000)⟩ ∧
    art129 true 1 true = some ⟨some (0, 6), some (500, 5000)⟩ ∧
    art129 true 2 false = none := by decide

/-- Source: DL 319-A/1976 [decreto] art. 130 (vigor 1900-01-01). Breach of art. 50 (disclosure of poll results): prison up to 1 year and fine 5000$00 to 100000$00. -/
def art130 (infringiuArt50 : Bool) : Option Sanction :=
  if infringiuArt50 then some ⟨some (0, 12), some (5000, 100000)⟩ else none

/-- Source: DL 319-A/1976 [decreto] art. 131 (vigor 1900-01-01). Candidates or proxies who breach art. 67 (unlawful receipts): prison up to 2 years and fine 20000$00 to 100000$00. -/
def art131 (candidatoOuMandatario infringiuArt67 : Bool) : Option Sanction :=
  if candidatoOuMandatario && infringiuArt67 then some ⟨some (0, 24), some (20000, 100000)⟩ else none

/-- Source: DL 319-A/1976 [decreto] art. 132 n.º 1 e 2 (vigor 1900-01-01). A candidate who fails to account for expenses paid or payable by others (art. 66), or whose candidacy exceeds the spending limit of art. 68 (`limite`): fine 20000$00 to 200000$00 (no prison). -/
def art132Candidate (naoContabilizouDespesasDeOutros : Bool) (despesas limite : Nat) : Option Sanction :=
  if naoContabilizouDespesasDeOutros || limite < despesas then some ⟨none, some (20000, 200000)⟩ else none

/-- Source: DL 319-A/1976 [decreto] art. 132 n.º 3 (vigor 1900-01-01). In both cases of n.º 1 and 2 the candidacy's subscribers are jointly liable for the payment of the fines. -/
def art132SubscribersJointlyLiable : Bool := true

/-- Source: DL 319-A/1976 [decreto] art. 132 n.º 4 (vigor 1900-01-01). Whoever made campaign expenses and did not report them to the CNE within 15 days after the election day: prison up to 6 months and fine 5000$00 to 50000$00. -/
def art132ReportFailure (fezDespesas : Bool) (electionDay reportDay : Nat) : Option Sanction :=
  if fezDespesas && electionDay + 15 < reportDay then some ⟨some (0, 6), some (5000, 50000)⟩ else none

/-- Source: DL 319-A/1976 [decreto] art. 133 (vigor 1900-01-01). Candidates who breach art. 69 (accounts): prison up to 2 years and fine 20000$00 to 2000000$00, subscribers jointly liable for the fine. -/
def art133 (candidato infringiuArt69 : Bool) : Option Sanction :=
  if candidato && infringiuArt69 then some ⟨some (0, 24), some (20000, 2000000)⟩ else none

/-- Source: DL 319-A/1976 [decreto] art. 134 n.º 1, 2 e 3 (vigor 1900-01-01). A person without electoral capacity who presents himself to vote: fine 500$00 to 5000$00; if fraudulently, assuming a registered citizen's identity: prison 2 to 8 years; whoever wilfully breaches art. 70: prison 2 to 8 years (the n.º 3 frame is independent of n.º 1). -/
def art134 (semCapacidadeApresentouSeAVotar fraudeIdentidade violouArt70Dolosamente : Bool) : Option Sanction :=
  if semCapacidadeApresentouSeAVotar && fraudeIdentidade then some ⟨prisaoMaior, none⟩
  else if violouArt70Dolosamente then some ⟨prisaoMaior, none⟩
  else if semCapacidadeApresentouSeAVotar then some ⟨none, some (500, 5000)⟩
  else none

/-- Source: DL 319-A/1976 [decreto] art. 135 (vigor 1900-01-01). Contributing to the admission to vote of someone without the right, or to the exclusion of someone with it, or a doctor who falsely certifies inability to vote: prison up to 2 years and fine 1000$00 to 10000$00. -/
def art135 (concorreuAdmissaoIndevida concorreuExclusaoIndevida medicoAtestouFalsamente : Bool) : Option Sanction :=
  if concorreuAdmissaoIndevida || concorreuExclusaoIndevida || medicoAtestouFalsamente
  then some ⟨some (0, 24), some (1000, 10000)⟩ else none

/-- Source: DL 319-A/1976 [decreto] art. 136 (vigor 1900-01-01). An authority who, wilfully, on election day and under any pretext, makes an elector leave home or stay away so that he cannot vote: prison up to 2 years and fine 5000$00 to 20000$00. -/
def art136 (autoridade dolo diaDaEleicao fezSairOuPermanecerFora : Bool) : Option Sanction :=
  if autoridade && dolo && diaDaEleicao && fezSairOuPermanecerFora
  then some ⟨some (0, 24), some (5000, 20000)⟩ else none

/-- Source: DL 319-A/1976 [decreto] art. 137 (vigor 1900-01-01). Voting more than once: prison 2 to 8 years. -/
def art137 (timesVoted : Nat) : Option Sanction :=
  if 1 < timesVoted then some ⟨prisaoMaior, none⟩ else none

/-- Source: DL 319-A/1976 [decreto] art. 138 (vigor 1900-01-01). Whoever accompanies a blind or disabled voter and wilfully misstates his will: prison 2 to 8 years. -/
def art138 (acompanhouCegoOuDeficiente dolo exprimiuInfielmente : Bool) : Option Sanction :=
  if acompanhouCegoOuDeficiente && dolo && exprimiuInfielmente then some ⟨prisaoMaior, none⟩ else none

end Law.Acts.DL_319_A_1976.P003
