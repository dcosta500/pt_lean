import Law.Common

/-!
# Decreto-Lei n.º 330/90 (Código da Publicidade, anexo), batch 007

## Articles formalized
Anexo art. 17 (alcoholic drinks: content conditions, 7h00-22h30 TV/radio ban, national symbols, events with minors),
art. 20-A (foods high in energy, salt, sugar, saturated and trans fats: banned places, 100 m radius, media bans with
the 30-minute window and the 25 % under-16 audience threshold, content conditions), art. 26 (advertising time: 15 % /
20 % daily, one hour of direct offers, 20 % per clock hour), art. 34 (coima frames by article and infractor type,
negligence), art. 35 (accessory sanctions: dolo requirement, two-year maxima), art. 39 (who decides coimas and
accessory sanctions; revenue split 20/20/60, art. 17 variant), art. 40 (competent authority per article, 40/60 split),
art. 41 (precautionary measures: triggers, no fault required, three working-day hearing, 60-day suspension cap).

## Modelling choices and readings
* Judgment facts (whether an ad "encoraja consumos excessivos", is "destinada a menores", whether a case is "grave")
  are named `Bool` inputs.
* Art. 17 n.º 2 «entre as 7 horas e as 22 horas e 30 minutos» is read as the half-open interval [7h00, 22h30[ of
  official time at the place of origin of the broadcast (n.º 3); time is minutes after midnight.
* Art. 20-A n.º 2 c) «num raio circundante de 100 metros» is read inclusively (≤ 100 m). N.º 3 a) «nos 30 minutos
  anteriores e posteriores» is read inclusively (gap ≤ 30 min); «um mínimo de 25 %» is ≥ 25 %. Audience share is in
  milli-percent (`Rate`).
* Art. 26: times in seconds. N.º 1's «formas de publicidade referidas no número seguinte» are the direct offers of
  n.º 2. N.º 3 caps «mensagens publicitárias» (spots) per clock hour (n.º 4), so direct offers are not counted there.
* Art. 34 n.º 1 b) and c) are still expressed in escudos in the DB text (only alínea a) was rewritten in euros by Lei
  30/2019). Escudo frames are kept in escudos; the conversion rate is not in the batch text and is a parameter
  (milli-escudos per euro) wherever amounts are compared.
* Art. 34 n.º 2 «a negligência é sempre punível, nos termos gerais»: only punishability is encoded; any reduction of the
  frame comes from the general regime, which is not in this batch.
* Art. 41 n.º 2 hearing is required «sempre que possível»: possibility is an input.

## Notes (not findings)
* `alcohol_frames_below_food_frames`: for any conversion rate above 400 escudos per euro, the whole individual frame
  of art. 34 n.º 1 b) (alcohol, art. 17) lies below the individual floor of alínea a) (which covers art. 20-A food ads),
  and the collective maximum of b) is below that of a). This is the consequence of Lei 30/2019 updating only alínea a);
  it is a gradation choice of the legislator, not a contradiction.
* Art. 26 (advertising time) appears in none of the lists of art. 34 n.º 1 (`art26_has_no_coima_frame`), although
  n.º 1 qualifies any infringement of the decree as a contraordenação. Art. 34 a) and art. 40 n.º 4 still cite arts. 25
  and 25-A, and b) cites art. 18, which the DB marks as revoked (2011 and 2008). These are left as notes.
* `art26_direct_offer_cap_binds`: with a daily transmission period above 20 hours, the extra 5 % allowed by n.º 1 is
  more than the one hour of direct offers allowed by n.º 2, so the 20 % daily ceiling cannot be reached.
* Art. 40 n.º 5 (40/60) and art. 39 n.os 4-5 (20/20/60) both speak of coima revenue; art. 40 is read as the special rule
  for the articles it lists. Art. 17 coimas are not listed in art. 40, so art. 39 n.º 5 governs them.

## Left out
Art. 39 n.os 1-2 (composition of the commission and its supporting body: organisational, encoded only as "the
commission decides coimas"); art. 41 n.os 3-4, 6-8 (discretionary powers and appeal "nos termos da lei geral").
-/

namespace Law.Acts.DL_330_1990.P007

open Law

/-! ## Art. 17: alcoholic drinks -/

/-- Content features of an alcohol ad relevant to art. 17 n.º 1 (each a judgment of the deciding body). -/
structure AlcoholContent where
  targetsMinors : Bool          -- a) dirige-se especificamente a menores / apresenta-os a consumir
  encouragesExcess : Bool       -- b)
  belittlesNonDrinkers : Bool   -- c)
  suggestsSuccess : Bool        -- d) sucesso, êxito social, especiais aptidões
  suggestsTherapeutic : Bool    -- e) propriedades terapêuticas, efeitos estimulantes ou sedativos
  linksSportOrDriving : Bool    -- f) exercício físico ou condução
  praisesAlcoholContent : Bool  -- g) teor de álcool como qualidade positiva

/-- Source: DL 330/1990 [anexo] art. 17 n.º 1 (vigor 2002-01-01). Alcohol advertising is consented only when none of
the features a)-g) is present, whatever the medium. -/
def art17ContentOk (c : AlcoholContent) : Bool :=
  !c.targetsMinors && !c.encouragesExcess && !c.belittlesNonDrinkers && !c.suggestsSuccess &&
  !c.suggestsTherapeutic && !c.linksSportOrDriving && !c.praisesAlcoholContent

inductive Medium where
  | television | radio | other
  deriving DecidableEq, Repr

/-- Source: DL 330/1990 [anexo] art. 17 n.º 2 (vigor 2002-01-01). Alcohol advertising on TV and radio is banned from
7h00 to 22h30 (`minute` = minutes after midnight, official time at the place of origin of the broadcast, n.º 3). -/
def art17TimeBanned (m : Medium) (minute : Nat) : Bool :=
  (m == .television || m == .radio) && 7 * 60 ≤ minute && minute < 22 * 60 + 30

/-- Context of an alcohol ad for art. 17 n.os 4-6. -/
structure AlcoholContext where
  medium : Medium
  minute : Nat                    -- official time at origin of broadcast (n.º 3)
  usesNationalSymbols : Bool      -- n.º 4
  forEventWithMinors : Bool       -- n.º 5: communication/advertising of an event in which minors take part
  atVenueOfEventWithMinors : Bool -- n.º 6: displayed where such an event takes place

/-- Source: DL 330/1990 [anexo] art. 17 n.os 1-6 (vigor 2002-01-01). Lawfulness of an alcohol ad: content conditions
of n.º 1, no TV/radio broadcast in the banned window (n.os 2-3), no association with national symbols (n.º 4), no brand
in communications of events with minors (n.º 5) nor at their venues (n.º 6). -/
def art17Allowed (c : AlcoholContent) (x : AlcoholContext) : Bool :=
  art17ContentOk c && !art17TimeBanned x.medium x.minute && !x.usesNationalSymbols &&
  !x.forEventWithMinors && !x.atVenueOfEventWithMinors

/-- The ban ends exactly at 22h30 and starts exactly at 7h00 (half-open reading of n.º 2). -/
theorem art17_window_edges :
    art17TimeBanned .radio (22 * 60 + 30) = false ∧ art17TimeBanned .radio (7 * 60) = true ∧
    art17TimeBanned .radio (7 * 60 - 1) = false := by
  decide

/-- Outside TV and radio the time window plays no role. -/
theorem art17_time_only_tv_radio (t : Nat) : art17TimeBanned .other t = false := by
  simp [art17TimeBanned]

/-! ## Art. 20-A: foods high in energy, salt, sugar, saturated or trans fats -/

inductive Place where
  | school            -- a) pré-escolar, básico, secundário
  | playground        -- b) parque infantil público ou aberto ao público
  | elsewhere
  deriving DecidableEq, Repr

/-- Where and how a HFSS ad is placed (art. 20-A n.º 2). -/
structure HfssPlacement where
  place : Place
  /-- Distance in metres to the nearest access of a school or playground. -/
  distToAccess : Nat
  /-- Ad element affixed in a commercial establishment (esplanade furniture, awnings, signs). -/
  inCommercialEstablishment : Bool
  /-- Sports, cultural or recreational activity organised by a school. -/
  schoolActivity : Bool

/-- Source: DL 330/1990 [anexo] art. 20-A n.º 2 (vigor 2019-06-22). HFSS advertising banned in schools, public
playgrounds, within 100 m of their accesses (except elements affixed in commercial establishments) and in school
activities. -/
def art20APlaceBanned (p : HfssPlacement) : Bool :=
  p.place == .school || p.place == .playground ||
  (p.distToAccess ≤ 100 && !p.inCommercialEstablishment) || p.schoolActivity

inductive HfssMedia where
  /-- TV, on-demand audiovisual or radio, near a programme. -/
  | broadcast (childrenProgramme : Bool) (under16Share : Rate) (gapMinutes : Nat) (inItsBreak : Bool)
  /-- Cinema, film with age rating for under-16s. -/
  | cinema (filmRatedForUnder16 : Bool)
  | publication (forUnder16 : Bool)
  /-- Internet sites, pages, social networks or apps. -/
  | internet (contentForUnder16 : Bool)
  | otherMedia
  deriving Repr

/-- Source: DL 330/1990 [anexo] art. 20-A n.º 3 (vigor 2019-06-22). Media bans: within 30 minutes before or after (and
in the breaks of) children's programmes or programmes with at least 25 % audience under 16; cinema films rated for
under-16s; publications and internet content for under-16s. -/
def art20AMediaBanned : HfssMedia → Bool
  | .broadcast kids share gap inBreak => (kids || share ≥ 25000) && (inBreak || gap ≤ 30)
  | .cinema r => r
  | .publication u => u
  | .internet u => u
  | .otherMedia => false

/-- Content features of art. 20-A n.º 4 (judgment inputs). -/
structure HfssContent where
  clearAndObjective : Bool
  linksToHealthBenefits : Bool
  /-- Any of alíneas a)-h) (excess, belittling, urgency, ease of purchase, exclusive consumption, status, children's
  characters, health claims omitting harm). -/
  anyListedPractice : Bool

/-- Source: DL 330/1990 [anexo] art. 20-A n.º 4 (vigor 2019-06-22). HFSS advertising must be clear and objective, must
not link consumption to health benefits and must avoid the practices a)-h). -/
def art20AContentOk (c : HfssContent) : Bool :=
  c.clearAndObjective && !c.linksToHealthBenefits && !c.anyListedPractice

/-- Source: DL 330/1990 [anexo] art. 20-A n.os 1-5 (vigor 2019-06-22). Lawfulness of an HFSS ad under the statutory
restrictions (n.º 5 self-regulation agreements may only add stricter limits, so they can only turn `true` to `false`:
`selfRegOk` is the result of any such agreement the advertiser joined). -/
def art20AAllowed (p : HfssPlacement) (m : HfssMedia) (c : HfssContent) (selfRegOk : Bool := true) : Bool :=
  !art20APlaceBanned p && !art20AMediaBanned m && art20AContentOk c && selfRegOk

/-- The 100 m radius exception for commercial establishments does not reach the schools and playgrounds themselves. -/
theorem art20A_exception_not_inside_school (d : Nat) (s : Bool) :
    art20APlaceBanned ⟨.school, d, true, s⟩ = true := by
  simp [art20APlaceBanned]

/-- A programme reaching the 25 % threshold triggers the same 30-minute window as a children's programme. -/
theorem art20A_share_threshold (share : Rate) (gap : Nat) (b : Bool) (h : 25000 ≤ share) :
    art20AMediaBanned (.broadcast false share gap b) = art20AMediaBanned (.broadcast true 0 gap b) := by
  simp [art20AMediaBanned, h]

/-! ## Art. 26: advertising time -/

/-- Daily advertising figures, in seconds. -/
structure DailyAdTime where
  transmission : Nat   -- daily transmission period
  spots : Nat          -- «mensagens publicitárias propriamente ditas»
  directOffers : Nat   -- offers to the public for sale, purchase, rental or services (n.º 2)

/-- Source: DL 330/1990 [anexo] art. 26 n.os 1-2 (vigor 1900-01-01). Daily limits: total ≤ 15 % of transmission; if
direct offers are included, total ≤ 20 % with spots ≤ 15 %; direct offers ≤ one hour a day. -/
def art26DailyOk (d : DailyAdTime) : Bool :=
  let total := d.spots + d.directOffers
  d.directOffers ≤ 3600 &&
  (if d.directOffers = 0 then total * 100 ≤ 15 * d.transmission
   else total * 100 ≤ 20 * d.transmission && d.spots * 100 ≤ 15 * d.transmission)

/-- Source: DL 330/1990 [anexo] art. 26 n.os 3-4 (vigor 1900-01-01). Spot time in each clock hour (from one full hour
to the next, n.º 4) ≤ 20 % of 3600 s. `perHour` lists the spot seconds of each clock hour. -/
def art26HourlyOk (perHour : List Nat) : Bool :=
  perHour.all (fun s => s * 100 ≤ 20 * 3600)

/-- Source: DL 330/1990 [anexo] art. 26 n.os 1-4 (vigor 1900-01-01). Both daily and hourly limits. -/
def art26Ok (d : DailyAdTime) (perHour : List Nat) : Bool :=
  art26DailyOk d && art26HourlyOk perHour

/-- If the channel transmits more than 20 hours a day, the 20 % ceiling of n.º 1 cannot be reached: spots are capped at
15 % and direct offers at one hour, which is less than the extra 5 %. -/
theorem art26_direct_offer_cap_binds (d : DailyAdTime) (h : 72000 < d.transmission)
    (ok : art26DailyOk d = true) : (d.spots + d.directOffers) * 100 < 20 * d.transmission := by
  unfold art26DailyOk at ok
  simp only [Bool.and_eq_true, decide_eq_true_eq] at ok
  obtain ⟨h1, h2⟩ := ok
  split at h2
  · simp at h2; omega
  · simp at h2; omega

/-! ## Art. 34: coimas -/

inductive Unit where
  | euro | escudo
  deriving DecidableEq, Repr

/-- A coima frame: bounds in whole units (euros or escudos as the DB text has them). -/
structure Frame where
  unit : Unit
  min : Nat
  max : Nat
  deriving DecidableEq, Repr

inductive Infractor where
  | natural | legal
  deriving DecidableEq, Repr

inductive Alinea where
  | a | b | c
  deriving DecidableEq, Repr

/-- Source: DL 330/1990 [anexo] art. 34 n.º 1 (vigor 2019-06-22). Which alínea covers an infringed article:
a) arts. 7-14, 16, 20, 20-A, 22-B, 23, 24, 25, 25-A; b) arts. 17, 18, 19; c) arts. 15, 21, 22, 22-A; `none` when the
article is in no list. -/
def art34Alinea (article : String) : Option Alinea :=
  if article ∈ ["7", "8", "9", "10", "11", "12", "13", "14", "16", "20", "20-A", "22-B", "23", "24", "25",
      "25-A"] then some .a
  else if article ∈ ["17", "18", "19"] then some .b
  else if article ∈ ["15", "21", "22", "22-A"] then some .c
  else none

/-- Source: DL 330/1990 [anexo] art. 34 n.º 1 a)-c) (vigor 2019-06-22). Frames: a) 1750-3750 € / 3500-45 000 €;
b) 200000$00-700000$00 / 500000$00-5000000$00; c) 75000$00-500000$00 / 300000$00-1600000$00 (natural / legal person).
-/
def frameOf : Alinea → Infractor → Frame
  | .a, .natural => ⟨.euro, 1750, 3750⟩
  | .a, .legal => ⟨.euro, 3500, 45000⟩
  | .b, .natural => ⟨.escudo, 200000, 700000⟩
  | .b, .legal => ⟨.escudo, 500000, 5000000⟩
  | .c, .natural => ⟨.escudo, 75000, 500000⟩
  | .c, .legal => ⟨.escudo, 300000, 1600000⟩

/-- Source: DL 330/1990 [anexo] art. 34 n.º 1 (vigor 2019-06-22). Coima frame by infringed article and infractor. -/
def art34Frame (article : String) (who : Infractor) : Option Frame :=
  (art34Alinea article).map (frameOf · who)

/-- Source: DL 330/1990 [anexo] art. 34 n.º 2 (vigor 2019-06-22). Negligence is always punishable: an infringement is
punishable if committed with dolo or negligence. -/
def art34Punishable (dolo negligence : Bool) : Bool := dolo || negligence

/-- Art. 26 (advertising time) is in none of the lists of art. 34 n.º 1. -/
theorem art26_has_no_coima_frame (w : Infractor) : art34Frame "26" w = none := by
  cases w <;> decide

/-- Value of `x` escudos in milli-euros at a rate of `r` milli-escudos per euro is `x * 10⁶ / r`; comparisons are
done cross-multiplied. `escudoBelowEuro r x e` says `x` escudos are worth less than `e` euros. -/
def escudoBelowEuro (r x e : Nat) : Prop := x * 1000 < e * r

/-- For any conversion rate above 400 escudos per euro, the whole individual frame for alcohol advertising
(art. 34 n.º 1 b), art. 17) lies below the individual floor for HFSS food advertising (alínea a), art. 20-A), and the
collective maximum for alcohol is below the collective maximum for food. -/
theorem alcohol_frames_below_food_frames (r : Nat) (h : 400000 < r) :
    escudoBelowEuro r 700000 1750 ∧ escudoBelowEuro r 5000000 45000 := by
  unfold escudoBelowEuro; omega

/-- In every alínea of art. 34 n.º 1 the natural-person maximum exceeds the legal-person minimum: the frames overlap,
so a legal person may receive a lower coima than a natural person for the same infringement. -/
theorem art34_frames_overlap (al : Alinea) : (frameOf al .legal).min < (frameOf al .natural).max := by
  cases al <;> decide

/-! ## Art. 35: accessory sanctions -/

inductive Accessory where
  | seizure          -- a) apreensão de objectos
  | ban (months : Nat) -- b) interdição temporária da actividade publicitária
  | loseSubsidy (months : Nat) -- c) privação de subsídio ou benefício
  | closure (months : Nat) -- d) encerramento temporário / cancelamento de licenças
  deriving Repr

/-- Source: DL 330/1990 [anexo] art. 35 n.os 1-3 (vigor 1900-01-01). An accessory sanction is admissible: seizure
always; b), c), d) only with dolo (n.º 2) and for at most two years (n.º 1 b), n.º 3). -/
def art35Admissible (dolo : Bool) : Accessory → Bool
  | .seizure => true
  | .ban m => dolo && m ≤ 24
  | .loseSubsidy m => dolo && m ≤ 24
  | .closure m => dolo && m ≤ 24

/-- Source: DL 330/1990 [anexo] art. 35 n.º 4 (vigor 1900-01-01). Publicity of the punishment, at the infractor's
expense, may be ordered only in serious or socially relevant cases. -/
def art35PublicityAllowed (seriousOrRelevant : Bool) : Bool := seriousOrRelevant

/-- Under negligence only the seizure of objects is available. -/
theorem art35_negligence_only_seizure (s : Accessory) (h : art35Admissible false s = true) :
    s = .seizure := by
  cases s <;> simp [art35Admissible] at h ⊢

/-! ## Arts. 39-40: deciding authority and revenue -/

inductive Authority where
  | commission        -- art. 39 n.º 1
  | minister          -- art. 39 n.º 3: member of Government for consumer protection
  | healthServices    -- art. 40 n.º 1 (DG Cuidados de Saúde Primários, DG Assuntos Farmacêuticos, RA services)
  | consumerDG        -- art. 40 n.º 2: Direção-Geral do Consumidor
  | gamingRegulator   -- art. 40 n.º 3: SRIJ and comissão de jogos do Turismo de Portugal
  | mediaRegulator    -- art. 40 n.º 4
  deriving DecidableEq, Repr

/-- Source: DL 330/1990 [anexo] art. 40 n.os 1-4 (vigor 2019-06-22). Special competence for coimas and accessory
sanctions: art. 19 health services, art. 20-A DG Consumidor, art. 21 gaming bodies, art. 24 (television), 25, 25-A
media regulator. -/
def art40Special (article : String) (television : Bool) : Option Authority :=
  if article = "19" then some .healthServices
  else if article = "20-A" then some .consumerDG
  else if article = "21" then some .gamingRegulator
  else if (article = "24" && television) || article = "25" || article = "25-A" then some .mediaRegulator
  else none

/-- Source: DL 330/1990 [anexo] art. 39 n.os 1, 3 (vigor 2002-01-01). Outside art. 40, coimas are applied by the
commission; accessory sanctions are proposed by it and decided by the Government member for consumer protection. -/
def deciding (article : String) (television accessory : Bool) : Authority :=
  match art40Special article television with
  | some a => a
  | none => if accessory then .minister else .commission

/-- Revenue split in milli-percent. -/
structure Split where
  instructing : Rate   -- entidade autuante / instrutora
  consumerInst : Rate  -- Instituto do Consumidor
  state : Rate         -- Estado
  alcoholFund : Rate   -- fund of art. 39 n.º 5 c)
  deriving DecidableEq, Repr

/-- Source: DL 330/1990 [anexo] art. 39 n.os 4-5 (vigor 2002-01-01). Source: DL 330/1990 [anexo] art. 40 n.º 5 (vigor
2019-06-22). Coima revenue: art. 40 articles 40 % instructing body / 60 % State; art. 17 coimas 20 % / 20 % / 60 %
alcohol fund; otherwise 20 % / 20 % / 60 % State. -/
def revenueSplit (article : String) (television : Bool) : Split :=
  if (art40Special article television).isSome then ⟨40000, 0, 60000, 0⟩
  else if article = "17" then ⟨20000, 20000, 0, 60000⟩
  else ⟨20000, 20000, 60000, 0⟩

/-- Every revenue split distributes exactly 100 %. -/
theorem revenueSplit_total (a : String) (tv : Bool) :
    let s := revenueSplit a tv
    s.instructing + s.consumerInst + s.state + s.alcoholFund = 100000 := by
  simp only [revenueSplit]
  split
  · rfl
  · split <;> rfl

/-! ## Art. 41: precautionary measures -/

/-- Grounds of art. 41 n.º 1 (and n.º 9: also political or religious advertising). -/
structure CautionGrounds where
  misleading : Bool
  illicitComparative : Bool
  riskToRecipientsMinorsOrPublic : Bool

/-- Source: DL 330/1990 [anexo] art. 41 n.º 1, n.º 9 (vigor 1900-01-01). Precautionary suspension, cessation or ban
may be ordered on a proposal of the supervising bodies when one of the grounds holds, regardless of fault or proof of
actual loss (fault is therefore not an input). -/
def art41MayOrder (g : CautionGrounds) (proposalBySupervisor : Bool) : Bool :=
  proposalBySupervisor && (g.misleading || g.illicitComparative || g.riskToRecipientsMinorsOrPublic)

/-- Source: DL 330/1990 [anexo] art. 41 n.º 2 (vigor 1900-01-01). The advertiser or medium owner must be heard first,
when possible, with a period of three working days. -/
def art41HearingDays : Nat := 3

/-- Source: DL 330/1990 [anexo] art. 41 n.º 2 (vigor 1900-01-01). The hearing requirement: if possible, the measure
may be adopted only after hearing or after the three-working-day period elapsed (`workingDaysElapsed`). -/
def art41HearingOk (possible heard : Bool) (workingDaysElapsed : Nat) : Bool :=
  !possible || heard || workingDaysElapsed ≥ art41HearingDays

/-- Source: DL 330/1990 [anexo] art. 41 n.º 5 (vigor 1900-01-01). A suspension must fix its duration expressly, at
most 60 days (`none` = no duration fixed). -/
def art41SuspensionOk (days : Option Nat) : Bool :=
  match days with
  | some d => d ≤ 60
  | none => false

/-- A suspension without a fixed duration is never valid, whatever the grounds. -/
theorem art41_open_ended_suspension_invalid : art41SuspensionOk none = false := rfl

end Law.Acts.DL_330_1990.P007
