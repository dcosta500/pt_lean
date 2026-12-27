import Law.Common
import Law.Prazos.Counting

/-!
# Lei Orgânica 1/2001 (Lei Eleitoral dos Órgãos das Autarquias Locais), batch 031: electoral capacity, immunities,
# candidacy lists, coalitions, groups of citizens, filing, review, appeals, withdrawal, campaign and airtime

## Articles formalized
2 (active electoral capacity), 5 (passive capacity), 9 (immunities), 12 (organisation of lists), 17 (coalitions),
18 (court review of coalitions), 19 (proponents of citizens' groups), 19-A (electronic subscription), 20 (place and
deadline of filing), 25 (publication and verification), 26 (procedural irregularities), 27 (rejection), 29
(complaints), 30 (draw), 31 (appeal), 33 (lodging of the appeal), 34 (decision), 35 (publication), 36 (withdrawal),
37 (absence of candidacies), 44 (sound propaganda), 47 (campaign period), 50 (assembly and demonstration), 57 (airtime).

## Modelling choices and readings
* Days are day numbers (`Day := Nat`, e.g. `Law.Date.toDays`) and times of day are minutes since
  00:00.
* Periods in days are counted by art. 229: «Os prazos previstos na presente lei são contínuos»
  (n.º 1), and where public services take part the end «considera-se referido ao termo do horário
  normal dos competentes serviços» (n.º 2; 18:00 for the filing of lists, n.º 3). They run on
  Saturdays, Sundays and holidays. The day of the event is out: the act does not say so, and it is
  read from art. 279 b) of the Código Civil.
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
  court is open. This is a reading. Art. 229 is silent; art. 231 applies the Código de Processo
  Civil to acts in court, except art. 139 n.os 4 and 5, and so not except art. 138 n.º 2, which
  moves the end. Its suspension in the court holidays (n.º 1) yields to art. 229 n.º 1. The
  alternative is that art. 229 is complete and nothing moves: it is `termoPrazo` with a court open
  every day (`tribunal_sempre_aberto`), and is also the result if the courts do open on those days
  for the elections.
* What does not move: "até ao N.º dia anterior" (`d + N ≤ election`), counted back from the election
  so that at least N days are left; the periods with no act in court (arts. 19-A n.º 4 b), 35
  n.º 1, 57 n.º 5); the acts with a fixed day (arts. 18 n.º 1, 20 n.º 3, 30 n.º 1); the months of
  art. 37 n.º 2.
* The periods are those of the general elections. In by-elections art. 228 shortens by 25 % «os
  prazos em dias», and so not those of 24, 48 or 72 hours (batch 036).
* Art. 2 n.º 1: "maiores de 18 anos" is read as 18 completed years or more (the voting age of CRP art. 49); the strict
  literal reading (more than 18 completed years) is `activeStrict` and differs exactly at age 18
  (`activeStrict_differs_at_18`). Residence "há mais de dois/três/quatro/cinco anos" is counted from
  the day the legal residence began to the day of assessment, from date to date (DL 47344/1966
  [anexo] art. 279 c)): from the day after the one on which the years end. The condition
  "de igual direito gozem ... os cidadãos portugueses" is the Boolean `reciprocal`.
  Art. 5 n.º 1 c) says "residência" without "legal"; the same field is used.
* Art. 9 n.º 1: flagrante delito, intentional crime and maximum penalty above 3 years (36 months) are read as cumulative.
* Art. 19 n.º 1/2: 3 % of the registered electors, rounded UP to a whole number of proponents (the statute does not say how
  to round; a whole number of citizens at least 3 % needs the ceiling). The brackets of n.º 2 c), d), e) are read as
  tiers (c: < 1500, d: 1500 to 4499, e: ≥ 4500), the intended reading, because "restantes" in e) points to the
  municipalities not in c) and d). The LITERAL reading is cumulative: a municipality with fewer than 1500 electors falls
  in both c) (at least 50) and d) (at least 150), so c) never changes the outcome (`cumulative_c_idle`), `Finding` below.
  Art. 19 n.º 5: "pelo menos 1 % de cidadãos recenseados de cada freguesia" is read as: among the proponents, those
  registered in the freguesia are at least 1 % of the electors registered there, for every freguesia. Whether the n.º 1/2
  minima also apply to those freguesia lists ("sem prejuízo do disposto no n.º 5") is not said; only the n.º 5 test is encoded.
* Art. 19-A n.º 4 b): the 10 days are read as a guaranteed cancellation window (the text does not say what happens after).
* Art. 25 n.º 2: "Nos cinco dias subsequentes" are the 5 days after the last day of the filing period. Art. 29 n.º 4: the two
  days run from the end of the response period of n.º 2 and 3. The statute does not say from when the 48 hours of art. 18
  n.º 3, art. 31 n.º 3 (72 hours) run for the Court's decision; they are counted from the lodging of the appeal.
* Art. 36 n.º 1: "até quarenta e oito horas antes do dia das eleições" is read as 48 hours before
  00:00 of election day, that is, the end of the third day before. It is counted back from a day,
  and is not a period that runs from an event, so the case law above does not reach it: the end
  does not move forward, which would leave less than 48 hours. The withdrawal is given to the
  judge, so by art. 229 n.º 2 it is in time until the court closes on that day. This departs from
  the general sentence of Acórdãos 486/2017 and 491/2017, «não se aplicando aos prazos eleitorais
  em horas o disposto no n.º 2 do artigo 229.º da LEOAL» (486/2017, point 10): they judged a
  period that runs forward from a notification, and this one is counted back from a day. The
  alternative is 24:00.
* Art. 37 n.º 2: "até ao 6.º mês posterior à data das eleições gerais, inclusive" is read as: the new election may be held
  on any day up to the end of the calendar month 6 (resp. 3) months after the month of the general election.
* Art. 44 n.º 2 / art. 50 n.º 7: sound propaganda is allowed from 09:00 to 22:00 inclusive; at the rallies of art. 50 n.º 7 the
  evening limit is extended to 02:00 of the next day (the original DL 406/74 limit is not in the text; only "até às 2 horas").
* Art. 47: the campaign starts on the 12th day before and ends at 24:00 of the "antevéspera" (2nd day before): 11 days.
* Art. 57 n.º 1: each of the two 15-minute blocks must lie wholly inside its window. Art. 57 n.º 5: the one-year
  retention is counted from the broadcast.

## Findings
* `cumulative_c_idle` / `cumulative_differs_below_1500`: depends on the reading. Art. 19 n.º 2 c)
  sets a floor of 50 for a «município com menos de 1500 eleitores», and d) one of 150 for a
  «município com menos de 4500 eleitores».
  - d) to the letter also includes the municipalities with fewer than 1500 electors: c) is
    redundant;
  - the letters are tiers, and d) starts where c) ends (`requiredProponents`). No defect.

## Left out
Art. 2 n.º 2, 5 n.º 2, 12 n.º 3 (only ordering), 17 n.º 3, 18 n.º 1 and 4 (content of the review), 19 n.º 3, 4, 6, 8, 9, 19-A n.º 1,
2, 3 (data content only in `intentionComplete`), 4 a), d)-g), 7, 8, 20 n.º 2, 25 n.º 1, 26 n.º 1, 29 n.º 6, 30 n.º 2, 3, 33 n.º 1, 4,
35 n.º 2 beyond the place, 37 n.º 3, 4, 44 n.º 1, 50 n.º 1, 2, 4, 5, 57 n.º 4: publication, notification or platform
duties and competences with no decidable condition.
-/

namespace Law.Acts.LO_1_2001.P031

open Law.Prazos (roll roll_ge roll_self pt)

/-- A day number (e.g. `Law.Date.toDays`). -/
abbrev Day := Nat

/-! ## Counting of periods (arts. 229 and 231) -/

/-- The court competent for the act: `aberto` says on which days it is open to the public,
`abertura` and `fecho` are the minutes at which it normally opens and closes. -/
structure Tribunal where
  aberto : Day → Bool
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
def termoPrazo (T : Tribunal) (evento : Day) (dias : Nat) : Day := roll T.aberto (evento + dias)

/-- Source: LO 1/2001 [anexo] art. 229 n.ºs 1, 2 (vigor 1900-01-01), art. 231 (vigor 2017-05-03).
An act in court with a period in days is in time from the day of the event on, before the last day
or, on it, until the court closes. -/
def atoNoPrazo (T : Tribunal) (evento : Day) (dias : Nat) (ato : Momento) : Bool :=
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

/-- `24 * k` hours after any minute of day `d` is a moment of day `d + k`. -/
theorem horas_em_dias (d minuto k : Nat) (h : minuto < 1440) :
    (d * 1440 + minuto + 60 * (24 * k)) / 1440 = d + k := by
  omega

/-- For a period in days, the other reading, in which nothing moves, is that of a court open every
day. -/
theorem tribunal_sempre_aberto (abertura fecho : Nat) (evento : Day) (dias : Nat) :
    termoPrazo ⟨fun _ => true, abertura, fecho⟩ evento dias = evento + dias :=
  roll_self _ _ rfl

/-- The move never shortens the period. -/
theorem termoPrazo_ge (T : Tribunal) (evento : Day) (dias : Nat) :
    evento + dias ≤ termoPrazo T evento dias :=
  roll_ge _ _

/-- Hour by hour, the end never comes before the hours have passed. -/
theorem termoHoras_ge (T : Tribunal) (evento : Momento) (horas : Nat) :
    evento.instante + 60 * horas ≤ (termoHoras T evento horas).instante := by
  simp only [termoHoras]
  generalize evento.instante + 60 * horas = fim
  have h : fim / 1440 ≤
      roll T.aberto (if T.fecho < fim % 1440 then fim / 1440 + 1 else fim / 1440) := by
    refine Nat.le_trans ?_ (roll_ge _ _)
    split <;> omega
  generalize roll T.aberto _ = util at h ⊢
  split
  · simp only [Momento.instante]
    omega
  · simp only [Momento.instante]
    omega

/-- For an event before the closing hour, the count hour by hour never ends after the other reading,
the closing of the `k`-th day. After the closing hour it can: `reclamacao_depois_do_fecho`. -/
theorem termoHoras_le_fecho (T : Tribunal) (evento : Momento) (k : Nat)
    (hd : T.fecho < 1440) (ha : T.abertura ≤ T.fecho) (he : evento.minuto ≤ T.fecho) :
    (termoHoras T evento (24 * k)).instante ≤
      (termoPrazo T evento.dia k) * 1440 + T.fecho := by
  have hq : (evento.instante + 60 * (24 * k)) / 1440 = evento.dia + k := by
    simp only [Momento.instante]
    omega
  have hr : (evento.instante + 60 * (24 * k)) % 1440 = evento.minuto := by
    simp only [Momento.instante]
    omega
  have hn : ¬ T.fecho < evento.minuto := by omega
  simp only [termoHoras, termoPrazo, hq, hr, hn, if_false]
  split
  · rename_i h
    simp only [Momento.instante, h]
    omega
  · simp only [Momento.instante]
    omega

/-! ## Electoral capacity (arts. 2 and 5) -/

/-- Origin of a citizen as the articles distinguish them. -/
inductive Origin where
  | portuguese
  | euMember
  | lusophone
  | other
  deriving DecidableEq, Repr

/-- A citizen for the purposes of electoral capacity. -/
structure Citizen where
  origin : Origin
  ageYears : Nat
  /-- Legally resident in Portugal since this day; `none`, no legal residence. -/
  residentSince : Option Date
  /-- The day on which the capacity is assessed. -/
  today : Date
  /-- The state of origin grants Portuguese citizens equal (reciprocal) electoral rights. -/
  reciprocal : Bool
  /-- Is registered as an elector (art. 5 requires "eleitores"). -/
  isElector : Bool
  deriving Repr

/-- Legal residence of more than `years` years on the day of assessment.
Source: LO 1/2001 [anexo] art. 2 n.º 1 c), d); art. 5 n.º 1 c), d) (vigor 1900-01-01). -/
def residentMoreThan (c : Citizen) (years : Nat) : Bool :=
  c.residentSince.any fun d => decide (Law.Prazos.addMonths d (12 * years) < c.today)

/-- Source: LO 1/2001 [anexo] art. 2 n.º 1 a) b) c) d) (vigor 1900-01-01). Active electoral capacity: adult (18+) and, by origin: Portuguese; EU with reciprocity; lusophone with legal residence > 2 years and reciprocity; others with residence > 3 years and reciprocity. -/
def activeCapacity (c : Citizen) : Bool :=
  c.ageYears ≥ 18 &&
  match c.origin with
  | .portuguese => true
  | .euMember => c.reciprocal
  | .lusophone => residentMoreThan c 2 && c.reciprocal
  | .other => residentMoreThan c 3 && c.reciprocal

/-- Source: LO 1/2001 [anexo] art. 2 n.º 1 (vigor 1900-01-01). The strict literal reading of "maiores de 18 anos": more than 18 completed years. -/
def activeStrict (c : Citizen) : Bool :=
  activeCapacity { c with ageYears := c.ageYears - 1 } && c.ageYears > 18

theorem activeStrict_differs_at_18 (today : Date) :
    activeCapacity ⟨.portuguese, 18, none, today, false, true⟩ = true ∧
    activeStrict ⟨.portuguese, 18, none, today, false, true⟩ = false := by
  simp [activeStrict, activeCapacity]

/-- Resident since 10 January 2024: a lusophone votes from 11 January 2026 on. -/
example : [10, 11].map (fun d => activeCapacity
    ⟨.lusophone, 30, some ⟨2024, 1, 10⟩, ⟨2026, 1, d⟩, true, true⟩) = [false, true] := by decide

/-- Source: LO 1/2001 [anexo] art. 5 n.º 1 a) b) c) d) (vigor 1900-01-01). Eligibility to local bodies: elector and, by origin: Portuguese; EU with reciprocity; lusophone with residence > 4 years and reciprocity; others with legal residence > 5 years and reciprocity. -/
def passiveCapacity (c : Citizen) : Bool :=
  c.isElector &&
  match c.origin with
  | .portuguese => true
  | .euMember => c.reciprocal
  | .lusophone => residentMoreThan c 4 && c.reciprocal
  | .other => residentMoreThan c 5 && c.reciprocal

/-- Between 2 and 4 years of residence a lusophone elector votes but is not eligible. -/
theorem lusophone_gap (since today : Date) (h1 : Law.Prazos.addMonths since 24 < today)
    (h2 : ¬ Law.Prazos.addMonths since 48 < today) :
    activeCapacity ⟨.lusophone, 18, some since, today, true, true⟩ = true ∧
    passiveCapacity ⟨.lusophone, 18, some since, today, true, true⟩ = false := by
  simp [activeCapacity, passiveCapacity, residentMoreThan, h1, h2]

/-- Between 3 and 5 years of residence the same holds for the other foreign nationals. -/
theorem other_gap (since today : Date) (h1 : Law.Prazos.addMonths since 36 < today)
    (h2 : ¬ Law.Prazos.addMonths since 60 < today) :
    activeCapacity ⟨.other, 18, some since, today, true, true⟩ = true ∧
    passiveCapacity ⟨.other, 18, some since, today, true, true⟩ = false := by
  simp [activeCapacity, passiveCapacity, residentMoreThan, h1, h2]

/-! ## Immunities (art. 9) -/

/-- Source: LO 1/2001 [anexo] art. 9 n.º 1 (vigor 1900-01-01). A candidate may be held in pre-trial detention only in flagrante delito, for an intentional crime punishable with a maximum prison term above 3 years (36 months). -/
def preventiveDetentionAllowed (flagrante dolosa : Bool) (maxPenaltyMonths : Nat) : Bool :=
  flagrante && dolosa && decide (maxPenaltyMonths > 36)

theorem detention_needs_all (f d : Bool) (m : Nat) (h : preventiveDetentionAllowed f d m = true) :
    f = true ∧ d = true ∧ m > 36 := by
  simp [preventiveDetentionAllowed] at h
  exact ⟨h.1.1, h.1.2, h.2⟩

/-- Source: LO 1/2001 [anexo] art. 9 n.º 2 (vigor 1900-01-01). Criminal proceedings against a candidate definitively indicted (pronúncia or equivalent) may continue only after the results are proclaimed. -/
def proceedingsMayContinue (definitivelyIndicted resultsProclaimed : Bool) : Bool :=
  !definitivelyIndicted || resultsProclaimed

/-! ## Organisation of lists (art. 12) -/

/-- Source: LO 1/2001 [anexo] art. 12 n.º 1 (vigor 1900-01-01). A list has as many candidates as seats and the number of substitutes required by art. 23 n.º 9 (a parameter). -/
def listComposition (candidates seats substitutes requiredSubstitutes : Nat) : Bool :=
  candidates == seats && substitutes == requiredSubstitutes

/-- Source: LO 1/2001 [anexo] art. 12 n.º 2 (vigor 1900-01-01). The seats count is published at least 120 days before the end of the term. -/
def seatsPublicationInTime (publication endOfTerm : Day) : Bool :=
  publication + 120 ≤ endOfTerm

/-- Source: LO 1/2001 [anexo] art. 12 n.º 3 (vigor 1900-01-01). Candidates are ordered as in the declaration of candidacy: `a` precedes `b` iff it appears earlier in it. -/
def precedes (declaration : List Nat) (a b : Nat) : Prop :=
  ∃ i j : Nat, i < j ∧ declaration[i]? = some a ∧ declaration[j]? = some b

/-! ## Coalitions (arts. 17 and 18) -/

/-- Source: LO 1/2001 [anexo] art. 17 n.º 1 and 2 (vigor 1900-01-01). A coalition has at least two parties; its constitution is documented, announced in two daily newspapers and communicated to the Tribunal Constitucional, both by the 65th day before the election. -/
def coalitionConstitutionValid (parties : Nat) (documentSigned : Bool) (newspapers : Nat)
    (announced communicated election : Day) : Bool :=
  decide (parties ≥ 2) && documentSigned && decide (newspapers ≥ 2) &&
  decide (announced + 65 ≤ election) && decide (communicated + 65 ≤ election)

/-- Source: LO 1/2001 [anexo] art. 17 n.º 4 (vigor 1900-01-01). An electoral coalition ceases as soon as the definitive result is made public, unless it is turned into a coalition of political parties. -/
def coalitionExists (now : Day) (definitiveResultPublic : Option Day) (transformed : Bool) : Bool :=
  match definitiveResultPublic with
  | none => true
  | some r => decide (now < r) || transformed

/-- Source: LO 1/2001 [anexo] art. 18 n.º 1 (vigor 1900-01-01). The Tribunal Constitucional verifies the coalition on the day after the communication. -/
def coalitionReviewDay (communication : Day) : Day := communication + 1

/-- Source: LO 1/2001 [anexo] art. 18 n.º 3 (vigor 1900-01-01); LO 1/2001 [anexo] art. 229 n.º 1;
LO 1/2001 [anexo] art. 231. Appeal to the plenary of the Tribunal Constitucional within 24 hours of
the posting of the edital (`afixacao`). -/
def coalitionAppealInTime (T : Tribunal) (afixacao recurso : Momento) : Bool :=
  atoNasHoras T afixacao 24 recurso

/-- Source: LO 1/2001 [anexo] art. 18 n.º 3 (vigor 1900-01-01); LO 1/2001 [anexo] art. 229 n.º 1;
LO 1/2001 [anexo] art. 231. The plenary decides the appeal within 48 hours (counted from the appeal;
the text does not say from when). -/
def coalitionAppealDecisionInTime (T : Tribunal) (recurso decisao : Momento) : Bool :=
  atoNasHoras T recurso 48 decisao

/-- Source: LO 1/2001 [anexo] art. 18 n.º 5 (vigor 1900-01-01). Coalitions already constituted and registered under the party law are exempt from the formalities of n.º 1 to 4 (but not from art. 17 n.º 2). -/
def subjectToCourtFormalities (previouslyRegistered : Bool) : Bool := !previouslyRegistered

/-! ## Groups of citizens (arts. 19 and 19-A) -/

/-- The kind of local body for the proponents requirement. -/
inductive Organ where
  | freguesia
  | municipio
  deriving DecidableEq, Repr

/-- 3 % of the electors, rounded up. -/
def threePercent (electors : Nat) : Nat := (3 * electors + 99) / 100

/-- Source: LO 1/2001 [anexo] art. 19 n.º 1 and 2 (vigor 2021-06-05). Number of proponents required: 3 % of the registered electors, corrected to the minimum 25 (freguesias < 500 electors), 50..2000 (other freguesias), 50 (municipalities < 1500), 150 (< 4500), 250..4000 (other municipalities); tier reading. -/
def requiredProponents (o : Organ) (electors : Nat) : Nat :=
  match o with
  | .freguesia =>
    if electors < 500 then max 25 (threePercent electors)
    else min 2000 (max 50 (threePercent electors))
  | .municipio =>
    if electors < 1500 then max 50 (threePercent electors)
    else if electors < 4500 then max 150 (threePercent electors)
    else min 4000 (max 250 (threePercent electors))

/-- Source: LO 1/2001 [anexo] art. 19 n.º 2 c) d) (vigor 2021-06-05). The literal cumulative reading for municipalities: every bracket whose condition holds applies (c and d both apply below 1500). -/
def requiredMunicipioCumulative (electors : Nat) : Nat :=
  let r := threePercent electors
  let r := if electors < 1500 then max 50 r else r
  let r := if electors < 4500 then max 150 r else r
  if electors < 1500 ∨ electors < 4500 then r else min 4000 (max 250 r)

theorem requiredProponents_mono (o : Organ) {a b : Nat} (h : a ≤ b) :
    requiredProponents o a ≤ requiredProponents o b := by
  unfold requiredProponents threePercent
  cases o <;> simp only [] <;> (repeat' split) <;> omega

/-- The 3 % rule never binds in the small brackets: a) c) d) are constant floors. -/
theorem small_brackets_constant (e : Nat) :
    (e < 500 → requiredProponents .freguesia e = 25) ∧
    (e < 1500 → requiredProponents .municipio e = 50) ∧
    (1500 ≤ e → e < 4500 → requiredProponents .municipio e = 150) := by
  unfold requiredProponents threePercent
  refine ⟨?_, ?_, ?_⟩ <;> intro h <;> (try intro h2) <;> simp only [] <;> (repeat' split) <;> omega

/-- Upper limits: 2000 for freguesias with 500 or more electors, 4000 for large municipalities. -/
theorem upper_limits (e : Nat) :
    (500 ≤ e → requiredProponents .freguesia e ≤ 2000) ∧ (4500 ≤ e → requiredProponents .municipio e ≤ 4000) := by
  unfold requiredProponents threePercent
  constructor <;> intro h <;> simp only [] <;> (repeat' split) <;> omega

/-- Cliffs: one more elector doubles the requirement for a freguesia (499 → 500) and
raises it from 150 to 250 for a municipality (4499 → 4500). -/
theorem cliffs :
    requiredProponents .freguesia 499 = 25 ∧ requiredProponents .freguesia 500 = 50 ∧
    requiredProponents .municipio 1499 = 50 ∧ requiredProponents .municipio 1500 = 150 ∧
    requiredProponents .municipio 4499 = 150 ∧ requiredProponents .municipio 4500 = 250 := by
  decide

/-- Finding that depends on the reading: if d) of art. 19 n.º 2 also covers the municipalities with
fewer than 1500 electors, bracket c) is idle and dropping it changes nothing. No defect if the
letters are tiers, as in `requiredProponents`. -/
theorem cumulative_c_idle (e : Nat) :
    requiredMunicipioCumulative e =
      (if e < 4500 then max 150 (threePercent e) else min 4000 (max 250 (threePercent e))) := by
  unfold requiredMunicipioCumulative threePercent
  simp only [] <;> (repeat' split) <;> omega

/-- The two readings differ below 1500 electors (50 against 150). -/
theorem cumulative_differs_below_1500 :
    requiredProponents .municipio 1000 = 50 ∧ requiredMunicipioCumulative 1000 = 150 := by
  decide

/-- Source: LO 1/2001 [anexo] art. 19 n.º 1 and 2 (vigor 2021-06-05). A list is validly proposed when the number of proponents reaches the required number. -/
def proponentsSufficient (o : Organ) (electors proponents : Nat) : Bool :=
  decide (proponents ≥ requiredProponents o electors)

/-- Source: LO 1/2001 [anexo] art. 19 n.º 5 (vigor 2021-06-05). Groups running for câmara and assembleia municipal may also run for the freguesias of the municipality if, in each freguesia, their proponents registered there are at least 1 % of the citizens registered there. Pairs are (proponents registered in the freguesia, citizens registered in it). -/
def freguesiaCandidacyAllowed (perFreguesia : List (Nat × Nat)) : Bool :=
  perFreguesia.all fun (p, r) => decide (100 * p ≥ r)

/-- Source: LO 1/2001 [anexo] art. 19 n.º 7 (vigor 2021-06-05). Each proponent entry must give full name, ID document type and number, freguesia of registration and signature. -/
def proponentEntryComplete (name idDoc freguesia signature : Bool) : Bool :=
  name && idDoc && freguesia && signature

/-- Source: LO 1/2001 [anexo] art. 19-A n.º 4 b) (vigor 2021-06-05), art. 229 n.º 1. The proponent
may cancel a subscription made on the platform within the following 10 consecutive days, if the
candidacy was not yet presented to the court. -/
def subscriptionCancellable (daysSinceSubscription : Nat) (candidacyPresented : Bool) : Bool :=
  decide (daysSinceSubscription ≤ 10) && !candidacyPresented

/-- Source: LO 1/2001 [anexo] art. 19-A n.º 4 c) (vigor 2021-06-05). Duplicate subscriptions are blocked; once cancelled, a new one is possible. -/
def newSubscriptionAllowed (hasActiveSubscription : Bool) : Bool := !hasActiveSubscription

/-- Source: LO 1/2001 [anexo] art. 19-A n.º 5 (vigor 2021-06-05). On death or ineligibility of a candidate the platform signatures stay valid unless the electors themselves say otherwise. -/
inductive ChangeCause where
  | death
  | ineligibility
  | other
  deriving DecidableEq, Repr

def signaturesRemainValid (cause : ChangeCause) (electorsObject : Bool) : Bool :=
  (cause == .death || cause == .ineligibility) && !electorsObject

/-- Source: LO 1/2001 [anexo] art. 19-A n.º 6 (vigor 2021-06-05). Only electors registered in the area of the authority may subscribe. -/
def mayRegisterSubscription (registeredInArea : Bool) : Bool := registeredInArea

/-- Source: LO 1/2001 [anexo] art. 19-A n.º 3 (vigor 2021-06-05). The intention of candidacy submitted on the platform contains: organ(s), ordered full list, agent's identification, agent's address, name symbol and acronym. -/
def intentionComplete (organs list agentId agentAddress denomination : Bool) : Bool :=
  organs && list && agentId && agentAddress && denomination

/-! ## Filing, review, rejection (arts. 20 to 27) -/

/-- Court before which lists are filed. -/
inductive FilingCourt where
  | generalJurisdiction
  | localCivil
  deriving DecidableEq, Repr

/-- Source: LO 1/2001 [anexo] art. 20 n.º 1 (vigor 1900-01-01). Lists are filed before the judge of the general-jurisdiction court of the municipality, unless it is covered by a local civil court, then before that judge. -/
def filingCourt (coveredByLocalCivil : Bool) : FilingCourt :=
  if coveredByLocalCivil then .localCivil else .generalJurisdiction

/-- Source: LO 1/2001 [anexo] art. 20 n.º 1, art. 229 n.ºs 2, 3 (vigor 1900-01-01). Filing is in
time up to the 55th day before the election, on that day until the court office closes at 18:00. -/
def filingInTime (filed : Momento) (election : Day) : Bool :=
  decide (filed.dia + 55 < election) ||
    (decide (filed.dia + 55 = election) && decide (filed.minuto ≤ 1080))

/-- Source: LO 1/2001 [anexo] art. 20 n.º 3 (vigor 1900-01-01). A list lodged at a proximity court is forwarded to the competent judge the same day. -/
def proximityForwardingInTime (received forwarded : Day) : Bool := forwarded == received

/-- Source: LO 1/2001 [anexo] art. 25 n.º 2, n.º 3, art. 229 n.º 1 (vigor 1900-01-01), art. 231
(vigor 2017-05-03). The judge verifies, and proponents, candidates and agents may challenge, in
the 5 days after the end of the filing period. In days only: the hour at which the court closes on
the last day, which limits a challenge (art. 229 n.º 2), is not checked. -/
def reviewWindowOpen (T : Tribunal) (filingDeadline day : Day) : Bool :=
  decide (filingDeadline < day) && decide (day ≤ termoPrazo T filingDeadline 5)

/-- For the elections of Sunday 12 October 2025 the filing period ends on Monday 18 August. The
fifth day after it is Saturday the 23rd: with the court closed at weekends the review runs until
Monday the 25th. -/
theorem revisao_2025_ate_segunda :
    (⟨2025, 8, 18⟩ : Law.Date).toDays + 55 = (⟨2025, 10, 12⟩ : Law.Date).toDays ∧
      termoPrazo ⟨pt.opn, 540, 1080⟩ (⟨2025, 8, 18⟩ : Law.Date).toDays 5 =
        (⟨2025, 8, 25⟩ : Law.Date).toDays := by
  decide +kernel

/-- Source: LO 1/2001 [anexo] art. 26 n.º 2, art. 229 n.ºs 1, 2 (vigor 1900-01-01), art. 231
(vigor 2017-05-03). Agents have 3 days after notification to cure irregularities, replace
ineligible candidates or argue that there are none. -/
def cureInTime (T : Tribunal) (notificacao : Day) (resposta : Momento) : Bool :=
  atoNoPrazo T notificacao 3 resposta

/-- Source: LO 1/2001 [anexo] art. 26 n.º 3 (vigor 1900-01-01); LO 1/2001 [anexo] art. 229 n.º 1;
LO 1/2001 [anexo] art. 231. A list lacking the required number of effective or substitute candidates
must be completed within 48 hours. -/
def completionInTime (T : Tribunal) (notificacao entrega : Momento) : Bool :=
  atoNasHoras T notificacao 48 entrega

/-- Source: LO 1/2001 [anexo] art. 26 n.º 4 and 5 (vigor 1900-01-01). A citizens' list may be changed by replacement for death, withdrawal or ineligibility, and the replacements may not exceed one third of the effective candidates; no new declaration of proposal is needed. -/
def citizenListReplacementAllowed (cause : Bool) (replacements effective : Nat) : Bool :=
  cause && decide (3 * replacements ≤ effective)

/-- A candidate; `ok` means eligible and with a process meeting all legal requirements. -/
structure Cand where
  id : Nat
  ok : Bool
  deriving Repr

/-- Source: LO 1/2001 [anexo] art. 27 n.º 2 (vigor 1900-01-01). Readjusted list: the eligible effective candidates keep their order and the missing places are filled, in order of precedence, by the fully compliant substitutes. -/
def readjust (effective substitutes : List Cand) : List Cand :=
  let kept := effective.filter (·.ok)
  kept ++ (substitutes.filter (·.ok)).take (effective.length - kept.length)

/-- Source: LO 1/2001 [anexo] art. 27 n.º 1 and 3 (vigor 1900-01-01). Ineligible candidates are rejected; the list is definitively rejected when, for lack of substitutes, the legal number of effective candidates cannot be reached. -/
def listAdmitted (effective substitutes : List Cand) : Bool :=
  (readjust effective substitutes).length == effective.length

/-- Source: LO 1/2001 [anexo] art. 27 n.º 2 (vigor 1900-01-01); LO 1/2001 [anexo] art. 229 n.º 1;
LO 1/2001 [anexo] art. 231. The agent has 24 hours to replace ineligible candidates before the list
is readjusted. -/
def replacementInTime (T : Tribunal) (notificacao entrega : Momento) : Bool :=
  atoNasHoras T notificacao 24 entrega

theorem readjust_all_ok (e s : List Cand) : ∀ c ∈ readjust e s, c.ok = true := by
  intro c hc
  simp only [readjust, List.mem_append, List.mem_filter] at hc
  rcases hc with h | h
  · exact h.2
  · have := List.mem_of_mem_take h
    simp only [List.mem_filter] at this
    exact this.2

/-- A list is admitted iff the compliant substitutes cover the number of ineligible effective candidates. -/
theorem listAdmitted_iff (e s : List Cand) :
    listAdmitted e s = true ↔ e.length - (e.filter (·.ok)).length ≤ (s.filter (·.ok)).length := by
  have h1 : (e.filter (·.ok)).length ≤ e.length := List.length_filter_le _ _
  simp only [listAdmitted, readjust, List.length_append, List.length_take, beq_iff_eq]
  omega

/-! ## Complaints, draw, appeal (arts. 29 to 35) -/

/-- Source: LO 1/2001 [anexo] art. 29 n.º 1 (vigor 1900-01-01); LO 1/2001 [anexo] art. 229 n.º 1;
LO 1/2001 [anexo] art. 231. Complaints against filing decisions are lodged within 48 hours of
notification. -/
def complaintInTime (T : Tribunal) (notificacao reclamacao : Momento) : Bool :=
  atoNasHoras T notificacao 48 reclamacao

/-- A decision notified on Thursday at 11:54: the 48 hours end on Saturday, so the complaint is in
time on Monday until the court opens, at 9:00, and not after (the dates of Acórdão 524/2017, where
the complaint of 9:25 was late). -/
theorem reclamacao_exemplo :
    let T : Tribunal := ⟨pt.opn, 540, 1020⟩
    let notificacao : Momento := ⟨(⟨2017, 8, 17⟩ : Law.Date).toDays, 714⟩
    let segunda := (⟨2017, 8, 21⟩ : Law.Date).toDays
    complaintInTime T notificacao ⟨segunda, 540⟩ = true ∧
      complaintInTime T notificacao ⟨segunda, 565⟩ = false := by
  decide +kernel

/-- Where the readings differ: notified on Monday at 10:00, a complaint on Wednesday at 16:00 comes
54 hours later. It is late hour by hour, and in time if the 48 hours are two days. -/
theorem reclamacao_54_horas :
    let T : Tribunal := ⟨pt.opn, 540, 1020⟩
    let segunda := (⟨2025, 8, 25⟩ : Law.Date).toDays
    complaintInTime T ⟨segunda, 600⟩ ⟨segunda + 2, 960⟩ = false ∧
      atoNoPrazo T segunda 2 ⟨segunda + 2, 960⟩ = true := by
  decide +kernel

/-- Notified on Monday 14 August 2017 at 19:02, after the closing hour: the 48 hours end on
Wednesday with the court closed, so the end is its opening on Thursday (in Acórdão 491/2017 no clear
start came before that Monday at 19:02, and the complaint of Wednesday at 19:02 was held in time).
In the other reading it is late. -/
theorem reclamacao_depois_do_fecho :
    let T : Tribunal := ⟨pt.opn, 540, 1020⟩
    let segunda := (⟨2017, 8, 14⟩ : Law.Date).toDays
    termoHoras T ⟨segunda, 1142⟩ 48 = ⟨segunda + 3, 540⟩ ∧
      complaintInTime T ⟨segunda, 1142⟩ ⟨segunda + 2, 1142⟩ = true ∧
      atoNoPrazo T segunda 2 ⟨segunda + 2, 1142⟩ = false := by
  decide +kernel

/-- Source: LO 1/2001 [anexo] art. 29 n.º 2, n.º 3 (vigor 1900-01-01); LO 1/2001 [anexo] art. 229
n.º 1; LO 1/2001 [anexo] art. 231. The answer to a complaint is due in 48 hours. Against an
admission the agent and representatives of the list are notified; against an ineligibility or
rejection, those of all the other lists, even if not admitted. -/
def answerInTime (T : Tribunal) (notificacao resposta : Momento) : Bool :=
  atoNasHoras T notificacao 48 resposta

/-- Who is notified to answer a complaint. -/
inductive ComplaintAgainst where
  | admission
  | ineligibilityOrRejection
  deriving DecidableEq, Repr

inductive Notified where
  | agentOfAdmittedList
  | otherLists
  deriving DecidableEq, Repr

def notifiedToAnswer : ComplaintAgainst → Notified
  | .admission => .agentOfAdmittedList
  | .ineligibilityOrRejection => .otherLists

/-- Source: LO 1/2001 [anexo] art. 29 n.º 4, art. 229 n.º 1 (vigor 1900-01-01), art. 231 (vigor
2017-05-03). The judge decides complaints within 2 days of the end of the answer period. -/
def complaintDecisionDeadline (T : Tribunal) (answerPeriodEnd : Day) : Day :=
  termoPrazo T answerPeriodEnd 2

/-- Source: LO 1/2001 [anexo] art. 29 n.º 5 (vigor 1900-01-01). The list of admitted lists is published once there are no complaints or all have been decided. -/
def admittedListsPublishable (complaintsFiled complaintsDecided : Nat) : Bool :=
  complaintsFiled == 0 || complaintsDecided == complaintsFiled

/-- Source: LO 1/2001 [anexo] art. 30 n.º 1 (vigor 1900-01-01). The draw of the order on the ballot is held on the day after the end of the filing period or, if there were complaints, after the decision of the complaint. -/
def drawDay (filingDeadline : Day) (lastComplaintDecision : Option Day) : Day :=
  match lastComplaintDecision with
  | none => filingDeadline + 1
  | some d => d + 1

/-- Source: LO 1/2001 [anexo] art. 30 n.º 1 (vigor 1900-01-01). Symbols for citizens' groups are drawn in Roman numerals from 1 to 20. -/
def validGroupSymbol (n : Nat) : Bool := decide (1 ≤ n ∧ n ≤ 20)

/-- Source: LO 1/2001 [anexo] art. 30 n.º 4 (vigor 1900-01-01). Names, acronyms and symbols are sent to the municipalities and court by the 40th day before the election. -/
def symbolsSentInTime (sent election : Day) : Bool := sent + 40 ≤ election

/-- Source: LO 1/2001 [anexo] art. 31 n.º 2 (vigor 2020-08-22); LO 1/2001 [anexo] art. 229 n.º 1;
LO 1/2001 [anexo] art. 231. Appeal to the Tribunal Constitucional within 48 hours of the posting of
the list of admitted lists (art. 29 n.º 5). The court has repeatedly counted them hour by hour
(Acórdão 444/2005 and those in the header). -/
def appealInTime (T : Tribunal) (afixacao recurso : Momento) : Bool :=
  atoNasHoras T afixacao 48 recurso

/-- The case of Acórdão 444/2005: lists posted on Thursday 1 September 2005 at 15:30. The 48 hours
end on Saturday, and the end moves to the opening of the court on Monday, here at 9:00. The appeal
sent that Monday at 16:40 is late. -/
theorem recurso_do_acordao_444_2005 :
    let T : Tribunal := ⟨pt.opn, 540, 1020⟩
    let afixacao : Momento := ⟨(⟨2005, 9, 1⟩ : Law.Date).toDays, 930⟩
    let segunda := (⟨2005, 9, 5⟩ : Law.Date).toDays
    termoHoras T afixacao 48 = ⟨segunda, 540⟩ ∧
      appealInTime T afixacao ⟨segunda, 1000⟩ = false := by
  decide +kernel

/-- Source: LO 1/2001 [anexo] art. 31 n.º 3 (vigor 2020-08-22); LO 1/2001 [anexo] art. 229 n.º 1;
LO 1/2001 [anexo] art. 231. Appeals on names, acronyms and symbols of citizens' groups are urgent
and are decided within 72 hours. -/
def symbolAppealDecisionInTime (T : Tribunal) (recurso decisao : Momento) : Bool :=
  atoNasHoras T recurso 72 decisao

/-- Source: LO 1/2001 [anexo] art. 33 n.º 2, n.º 3, art. 229 n.ºs 1, 2 (vigor 1900-01-01), art.
231 (vigor 2017-05-03). The answer to an appeal is due in two days. For a favourable decision the
agent of the list concerned answers; for an adverse one, the agents of the other candidacies that
took part in the complaint. -/
def appealAnswerInTime (T : Tribunal) (notificacao : Day) (resposta : Momento) : Bool :=
  atoNoPrazo T notificacao 2 resposta

inductive DecisionKind where
  | favourable
  | adverse
  deriving DecidableEq, Repr

def appealRespondents : DecisionKind → Notified
  | .favourable => .agentOfAdmittedList
  | .adverse => .otherLists

/-- Source: LO 1/2001 [anexo] art. 34 n.º 1, art. 229 n.º 1 (vigor 1900-01-01), art. 231 (vigor
2017-05-03). The Tribunal Constitucional decides within 10 days of receiving the records and
communicates the decision the same day. -/
def tcDecisionDeadline (T : Tribunal) (receipt : Day) : Day := termoPrazo T receipt 10

def tcCommunicatedSameDay (decision communication : Day) : Bool := communication == decision

/-- Source: LO 1/2001 [anexo] art. 34 n.º 2 (vigor 1900-01-01). One judgment per electoral circle, deciding all appeals of its lists: the number of judgments is the number of circles with at least one appeal. -/
def judgmentCount (appealsPerCircle : List Nat) : Nat :=
  (appealsPerCircle.filter (· > 0)).length

theorem judgmentCount_le (l : List Nat) : judgmentCount l ≤ l.length := List.length_filter_le _ _

/-- Kind of election for publication (art. 35). -/
inductive ElectionKind where
  | municipalBodies
  | freguesiaAssembly
  deriving DecidableEq, Repr

inductive Place where
  | courtDoor
  | municipalityHall
  | allJuntasOfMunicipality
  | thisJunta
  | otherLocalPlaces
  deriving DecidableEq, Repr

/-- Source: LO 1/2001 [anexo] art. 35 n.º 1 (vigor 1900-01-01). The mayor publishes the admitted lists within 5 days of receiving them, by notices on the doors of the court, the town hall and the juntas (municipal bodies) or at the junta and usual places of the freguesia (freguesia assembly). -/
def publicationPlaces : ElectionKind → List Place
  | .municipalBodies => [.courtDoor, .municipalityHall, .allJuntasOfMunicipality]
  | .freguesiaAssembly => [.thisJunta, .otherLocalPlaces]

/-- Source: LO 1/2001 [anexo] art. 35 n.º 1, art. 229 n.º 1 (vigor 1900-01-01). Five consecutive
days. The end does not move: the act is the mayor's own, and not in court. -/
def publicationDeadline (received : Day) : Day := received + 5

/-! ## Withdrawal and absence of candidacies (arts. 36 and 37) -/

/-- Source: LO 1/2001 [anexo] art. 36 n.º 1 (vigor 2017-05-03), art. 229 n.º 2. A list may withdraw
until 48 hours before election day: until the court closes (`fecho`) on the third day before. -/
def withdrawalInTime (fecho : Nat) (desistencia : Momento) (election : Nat) : Bool :=
  decide (desistencia.dia + 3 < election) ||
    (decide (desistencia.dia + 3 = election) && decide (desistencia.minuto ≤ fecho))

/-- A withdrawal in time always comes at least 48 hours before 00:00 of election day. -/
theorem desistencia_48_horas (fecho : Nat) (d : Momento) (e : Nat)
    (hm : d.minuto < 1440) (h : withdrawalInTime fecho d e = true) :
    d.dia * 1440 + d.minuto + 60 * 48 ≤ e * 1440 := by
  simp [withdrawalInTime] at h
  omega

/-- Source: LO 1/2001 [anexo] art. 36 n.º 2 (vigor 2017-05-03). A list's withdrawal is communicated by the party or coalition, or for a citizens' group by a request signed by a majority of the candidates or of the proponents. -/
def withdrawalNoticeValid (isCitizensGroup byProponentEntity : Bool)
    (signedCandidates totalCandidates signedProponents totalProponents : Nat) : Bool :=
  if isCitizensGroup then
    decide (2 * signedCandidates > totalCandidates) || decide (2 * signedProponents > totalProponents)
  else byProponentEntity

/-- Source: LO 1/2001 [anexo] art. 36 n.º 3 (vigor 2017-05-03), art. 229 n.º 2. A candidate may
withdraw until the same moment by a declaration with notarised signature; the list stays valid.
Returns whether the withdrawal is valid. -/
def candidateWithdrawalValid (fecho : Nat) (desistencia : Momento) (election : Day)
    (notarisedSignature : Bool) : Bool :=
  withdrawalInTime fecho desistencia election && notarisedSignature

/-- Why there are no lists. -/
inductive NoListCause where
  | notFiled
  | withdrawnOrRejected
  deriving DecidableEq, Repr

/-- Month index of a (year, month) pair. -/
def monthIndex (y m : Nat) : Nat := 12 * y + m

/-- Source: LO 1/2001 [anexo] art. 37 n.º 2 (vigor 2011-12-01). The new election is held up to the 6th month after the general elections if no lists were filed, up to the 3rd month if the lists were withdrawn or rejected, in both cases inclusive of that month. -/
def newElectionInTime (cause : NoListCause) (genY genM newY newM : Nat) : Bool :=
  let limit := match cause with
    | .notFiled => 6
    | .withdrawnOrRejected => 3
  decide (monthIndex genY genM < monthIndex newY newM) && decide (monthIndex newY newM ≤ monthIndex genY genM + limit)

/-- The latest month admitted after a withdrawal is three months earlier than after non-filing. -/
theorem newElection_gap :
    newElectionInTime .notFiled 2025 10 2026 4 = true ∧ newElectionInTime .withdrawnOrRejected 2025 10 2026 4 = false := by
  decide

/-! ## Campaign (arts. 44, 47, 50, 57) -/

/-- Source: LO 1/2001 [anexo] art. 47 (vigor 1900-01-01). The campaign starts on the 12th day before and ends at 24:00 of the 2nd day before election day. -/
def inCampaign (election day : Day) : Bool :=
  decide (election - 12 ≤ day) && decide (day ≤ election - 2)

/-- The campaign lasts 11 days and never includes the eve or the election day. -/
theorem campaign_days (e : Nat) (h : 12 ≤ e) :
    (∀ d, inCampaign e d = true ↔ e - 12 ≤ d ∧ d ≤ e - 2) ∧ (e - 2) - (e - 12) + 1 = 11 ∧
    inCampaign e (e - 1) = false ∧ inCampaign e e = false := by
  have h1 : (e - 2) - (e - 12) + 1 = 11 := by omega
  have h2 : inCampaign e (e - 1) = false := by
    unfold inCampaign
    have : ¬ (e - 1 ≤ e - 2) := by omega
    simp [this]
  have h3 : inCampaign e e = false := by
    unfold inCampaign
    have : ¬ (e ≤ e - 2) := by omega
    simp [this]
  exact ⟨fun d => by simp [inCampaign], h1, h2, h3⟩

/-- Source: LO 1/2001 [anexo] art. 44 n.º 2 (vigor 1900-01-01). Sound propaganda is not allowed before 09:00 nor after 22:00 (minutes since midnight); art. 50 n.º 7 extends the evening limit to 02:00 of the next day at campaign rallies. -/
def soundPropagandaAllowed (minuteOfDay : Nat) (atRally : Bool) : Bool :=
  (decide (540 ≤ minuteOfDay) && decide (minuteOfDay ≤ 1320)) ||
  (atRally && decide (minuteOfDay ≤ 120))

/-- Source: LO 1/2001 [anexo] art. 50 n.º 7 (vigor 2011-12-01). The time limit for rallies and demonstrations is extended to 02:00 of the next day (minutes counted from 00:00 of the day it began). -/
def rallyEndInTime (minutesSinceStartOfDay : Nat) : Bool := minutesSinceStartOfDay ≤ 26 * 60

/-- Source: LO 1/2001 [anexo] art. 50 n.º 3 (vigor 2011-12-01). Parades may be held any day and at any time, limited only by freedom of work and traffic, public order and the rest of citizens. -/
def paradeAllowed (breachesWork breachesTraffic breachesOrder breachesRest : Bool) : Bool :=
  !(breachesWork || breachesTraffic || breachesOrder || breachesRest)

/-- Source: LO 1/2001 [anexo] art. 50 n.º 6 (vigor 2011-12-01). Police presence at a candidacy's meetings may be requested only by the party organs or first proponent of n.º 2; they are responsible for order if they do not request it. -/
def policeRequestAllowed (isNotifyingEntity : Bool) : Bool := isNotifyingEntity

def organiserResponsibleForOrder (requested : Bool) : Bool := !requested

/-- Source: LO 1/2001 [anexo] art. 50 n.º 8 (vigor 2011-12-01); LO 1/2001 [anexo] art. 229 n.º 1;
LO 1/2001 [anexo] art. 231. Appeal to the Tribunal Constitucional within 48 hours. -/
def assemblyAppealInTime (T : Tribunal) (decisao recurso : Momento) : Bool :=
  atoNasHoras T decisao 48 recurso

/-- A daily airtime block, in minutes since 00:00. -/
structure Block where
  start : Nat
  stop : Nat
  deriving DecidableEq, Repr

/-- Source: LO 1/2001 [anexo] art. 57 n.º 1 (vigor 2017-05-03). Daily airtime is 30 minutes in two blocks of 15 consecutive minutes, one between 07:00 and 12:00 and the other between 19:00 and 24:00. -/
def airtimeValid (morning evening : Block) : Bool :=
  decide (morning.stop = morning.start + 15) && decide (420 ≤ morning.start) && decide (morning.stop ≤ 720) &&
  decide (evening.stop = evening.start + 15) && decide (1140 ≤ evening.start) && decide (evening.stop ≤ 1440)

/-- Total daily airtime is always exactly 30 minutes when valid. -/
theorem airtime_total (m e : Block) (h : airtimeValid m e = true) :
    (m.stop - m.start) + (e.stop - e.start) = 30 := by
  simp [airtimeValid] at h
  omega

/-- Source: LO 1/2001 [anexo] art. 57 n.º 2 (vigor 2017-05-03). Operators indicate the schedule to the judge at the latest 10 days before the campaign opens. -/
def scheduleIndicatedInTime (indicated campaignStart : Day) : Bool := indicated + 10 ≤ campaignStart

/-- Source: LO 1/2001 [anexo] art. 57 n.º 3 (vigor 2017-05-03). Each block is marked by identifying separators and the holder identified at the beginning and end. -/
def blockMarkedProperly (separators holderAtStart holderAtEnd : Bool) : Bool :=
  separators && holderAtStart && holderAtEnd

/-- Source: LO 1/2001 [anexo] art. 57 n.º 5 (vigor 2017-05-03). Operators keep a recording of each airtime programme for one year (from broadcast, 29 February clamped to 28 February). -/
def retentionEnd (broadcast : Law.Date) : Law.Date :=
  ⟨broadcast.y + 1, broadcast.m, if broadcast.m = 2 ∧ broadcast.d = 29 then 28 else broadcast.d⟩

def retentionMet (broadcast today : Law.Date) (stillKept : Bool) : Bool :=
  stillKept || decide (retentionEnd broadcast < today)

end Law.Acts.LO_1_2001.P031
