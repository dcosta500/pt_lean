import Law.Common
import Law.Prazos.Counting

/-!
# Lei 98/2015 (regime jurídico da ourivesaria e das contrastarias, RJOC), batch 001

## Articles formalized
Lei body ([decreto]): art. 3 (licence for former exempt entities), art. 4 n.ºs 2 and 3 (reassessment of official
appraisers), art. 5, art. 6, art. 7 (transitional regime for used-metal dealers, sealing of premises), art. 9
(entry into force).
Annex ([anexo], the RJOC): art. 2 (scope, optional marking), art. 3 (definitions with a decidable content: artefactos
de artista, de interesse especial, revestidos, toque), art. 9 (marking exemption by weight), art. 12 (deposit of foreign
marks), art. 15 (toques of special-interest artefacts), art. 15-A (used articles), art. 28 (approval of the mark),
art. 30 (idoneidade), art. 31 (10-year right of use), art. 32 (single mark, 5-year registry), art. 34 (transfer to
heirs, precarious possession), art. 36 (reform of the punch), art. 41 (start of activity, fairs), art. 43 (changes and
cancellation), art. 47 (appraisers, tolerances), art. 62 (exposure for sale), art. 65 (auctions).

## Modelling choices and readings
* Dates are `Law.Date`. The last day of a period is inside it, so a breach exists only on the days
  after it. The publication date 2015-08-18 is taken from the header of the act in the DB.
* Periods of the annex: «À contagem dos prazos previstos no RJOC aplica-se o Código do
  Procedimento Administrativo» (Lei 98/2015 [anexo] art. 108 n.º 1, vigor 2017-11-01). They run in
  working days and an end on a day the service is closed moves (`fimPrazo`, CPA art. 87 b), c) and
  f)). The dilação of CPA art. 88 is not included.
* Periods of the decree (arts. 3 to 7 and 9): art. 108 speaks only of the RJOC, which is the annex.
  They run in continuous days. An end on a Sunday or a holiday is not moved here: this is a
  limitation of the module, since CC art. 279 e), through art. 296, would move it. The 180 days of
  art. 5 end on Sunday, 14 February 2016, and `art5OnTime` refuses the 15th.
* Art. 9 (decreto): "entra em vigor no prazo de 90 dias a contar da data da sua publicação" is read as entry into
  force exactly 90 days after publication.
* Art. 7 n.º 2 does not say when its 180 days start; the start date is an input.
* Art. 7 n.º 3: "não licenciados ou relativamente aos quais não se verifique existir pedido de licenciamento em
  tramitação" read as unlicensed AND without a pending application (a plain disjunction would also seal licensed
  operators that simply have no application, which is absurd).
* Weights are in milligrams (0,5 g = 500 mg). Toques are in parts per thousand.
* Art. 3 c) "no máximo 10 % de metal precioso" does not say 10 % of what; it is taken as a share in per mille of the
  article (input).
* Art. 3 f): two readings of the grammar ("de reconhecido merecimento ... fabricados antes de 1882 e os que
  contenham marcas de extintos contrastes municipais"): the adopted one requires the recognised merit in both cases;
  `specialInterestB` gives the other. `specialInterest_readings_differ` gives the case where they differ.
* Art. 9 n.º 4: for an article of several precious metals, every metal present must be under its own limit with the
  total weight of all metals (n.º 5). Palladium is not named, so a palladium article is never exempt.
* Art. 15 n.º 1: a) is read as the specific rule (750) for articles with extinct municipal marks and b) as the
  rule (375) for the others; `art15_readingB_makes_a_vacuous` shows the other (cumulative permissions) reading
  would empty a).
* Art. 28 n.º 4: "interrompendo-se o prazo" is either a suspension (the days used count) or a restart. Both are
  defined; `art28_suspension_vs_restart_differ` gives a case. The pauses are taken inside the
  period and without overlap.
* Art. 30 n.º 2 b): "puníveis com pena de prisão superior a seis meses" is read as the maximum of the penalty frame.
  "nos últimos cinco anos" is read as up to the fifth anniversary of the insolvency decision (inclusive).
* Art. 32 n.º 7 sanctions "n.os 1 ou 2"; n.º 1 only grants a faculty, so it is read as keeping a single mark for
  two activities without having requested it.
* Art. 34 n.º 3: the 150 days are the duration of a possession, not a period for an act, and are
  read as continuous days. If art. 108 also covers them, the 150 days are working days, and the
  420 stay continuous (more than six months, CPA art. 87 d)).
* Art. 34 n.º 3: the 150 days run from the start of the precarious possession; "uso para além do prazo máximo de
  prorrogação" is read as use beyond 420 days in total (or with more than 3 extensions); other overruns of the
  authorised period are the "primeira parte do n.º 3" (leve).
* Art. 41 n.º 7: the "antecedência de 15 dias" is counted back from the start of the fair, in
  working days, because art. 108 does not leave it out (`art41FairParticipationOk`). The other
  reading takes 15 continuous days (`art41FairParticipationOkContinuous`); art. 65 n.º 2 says
  «dias seguidos» when it wants them. `art41_notice_readings_differ` gives a case.
* Art. 47 n.º 5: the tolerance is a percentage of the true value of the item ("seu valor"); the DB gives no other base.
* Art. 62 n.º 7 / art. 65 n.º 1 b): artists are exempt unconditionally, retailers only when they sell exclusively
  special-interest or proven over-50-year used articles (`art62_exemption_readings_differ`).
* Art. 65 n.º 2: "20 dias seguidos" are calendar days; the notice must be given at least 20 days before the sale.
* Offence classes (leve, grave, muito grave) are returned as `Gravity`; the coima frames are in the RJCE and are not
  part of this act. Articles outside this batch (art. 11, 14, 25, 26, 35, 45, 63, 66, 67, 68) are parameters.

## Findings
* `art3_deadline_precedes_entry_into_force`: depends on the reading. Art. 3 (decreto) gives the
  former exempt entities «60 dias a contar da publicação da presente lei» to obtain the licence
  «exigida no regime jurídico da ourivesaria e das contrastarias», and art. 9 (decreto) makes the
  law enter into force «no prazo de 90 dias a contar da data da sua publicação». Art. 7 n.º 1 counts
  its own 60 days from the entry into force. The transitional rule is exhausted.
  - the licence is required only from the entry into force, art. 3 included: the deadline to obtain
    it ends 30 days before the requirement and its offence exist;
  - art. 3 gives on purpose a period to prepare, before the regime applies, or its 60 days are
    counted from the entry into force as in art. 7. No defect.

## Left out
Art. 4 n.º 1 (automatic transition of the official appraisers, with INCM making the annotation); art. 5 (annex,
organisational: missions and competences of the Contrastarias, triaged); the many purely definitional alíneas of
art. 3 (annex), n.ºs 2 and 4 of art. 7 (decreto) (notification to the Contrastarias), art. 9 n.º 2 expert opinion,
art. 12 n.º 2 c) content of the plates, art. 28 n.ºs 1, 2, 5, 11, 12 (organisational), art. 36 n.ºs 1 and 3 (faculties),
art. 41 n.º 3, art. 43 n.º 3, art. 47 n.º 3, art. 62 n.º 5.
-/

namespace Law.Acts.Lei_98_2015.P001

open Law
open Law.Prazos (cpaEnd pt)

/-- Classes of economic offence ("contraordenação económica") used by the RJOC; the coima frames are in the RJCE. -/
inductive Gravity where
  | leve
  | grave
  | muitoGrave
  deriving DecidableEq, Repr

/-- A date `n` years later (same month and day; a 29 February maps to a day that is compared by key). -/
def addYears (d : Date) (n : Nat) : Date := ⟨d.y + n, d.m, d.d⟩

/-- Number of days from `a` to `b` (0 if `b` is not later). -/
def daysBetween (a b : Date) : Nat := b.toDays - a.toDays

/-- Last day of a period of `n` days of the RJOC that starts with an event on `d`: working days, and
an end on a day the service is closed moves to the next working day.

Source: Lei 98/2015 [anexo] art. 108 n.º 1 (vigor 2017-11-01);
DL 4/2015 [anexo] art. 87 b), c) e f) (vigor 1900-01-01). -/
def fimPrazo (d : Date) (n : Nat) : Date := Date.ofDays (cpaEnd pt false d.toDays n)

/-- Number of working days from `a` (counted) to `b` (not counted). -/
def diasUteisEntre (a b : Date) : Nat :=
  (List.range (daysBetween a b)).countP (fun i => pt.biz (a.toDays + i))

/-! ## Lei body: decreto -/

/-- Source: Lei 98/2015 [decreto] art. 9 (vigor 1900-01-01). Publication date 2015-08-18 and entry into force 90 days
later. -/
def publication : Date := ⟨2015, 8, 18⟩

/-- Source: Lei 98/2015 [decreto] art. 9 (vigor 1900-01-01). The law enters into force 90 days after publication. -/
def entryIntoForce : Date := publication.addDays 90

/-- Source: Lei 98/2015 [decreto] art. 9 (vigor 1900-01-01). Whether the law is in force on `d`. -/
def inForce (d : Date) : Bool := decide (entryIntoForce ≤ d)

/-- Source: Lei 98/2015 [decreto] art. 3 (vigor 1900-01-01). Last day to obtain the licence: 60 days from publication. -/
def art3Deadline : Date := publication.addDays 60

/-- Facts about one establishment for art. 3. -/
structure Art3Facts where
  /-- Was dispensed from matrícula and licence under art. 15 n.º 3 of the Regulamento das Contrastarias. -/
  wasDispensed : Bool
  /-- Sells articles with precious metals there. -/
  sellsPreciousMetalArticles : Bool
  /-- Date the licence was obtained, if ever. -/
  licenceObtainedOn : Option Date

/-- Source: Lei 98/2015 [decreto] art. 3 (vigor 1900-01-01). A previously dispensed entity selling precious-metal
articles is in breach (a very grave offence) on `on` if the licence was not obtained by the deadline. -/
def art3VeryGraveOffence (f : Art3Facts) (on : Date) : Bool :=
  f.wasDispensed && f.sellsPreciousMetalArticles && decide (art3Deadline < on) &&
    (match f.licenceObtainedOn with
     | none => true
     | some d => decide (art3Deadline < d))

/-- Source: Lei 98/2015 [decreto] art. 4 n.º 2 (vigor 1900-01-01). Last day of the reassessment test: 180 days from
entry into force. -/
def art4ReassessmentDeadline : Date := entryIntoForce.addDays 180

/-- Source: Lei 98/2015 [decreto] art. 4 n.º 2 (vigor 1900-01-01). An official appraiser must take the reassessment
test if more than 10 years in practice since appointment. -/
def art4MustReassess (yearsInPractice : Nat) : Bool := decide (10 < yearsInPractice)

/-- Source: Lei 98/2015 [decreto] art. 4 n.º 3 (vigor 1900-01-01). A new test must be possible after a justified absence
not imputable to the candidate, or after a negative first result. -/
def art4RetestAllowed (justifiedAbsenceNotImputable negativeFirstResult : Bool) : Bool :=
  justifiedAbsenceNotImputable || negativeFirstResult

/-- Source: Lei 98/2015 [decreto] art. 4 n.º 3 (vigor 1900-01-01). The new test must be possible within 45 days of the
first. -/
def art4RetestDeadline (firstTest : Date) : Date := firstTest.addDays 45

/-- Source: Lei 98/2015 [decreto] art. 5 (vigor 1900-01-01). The security system of RJOC art. 67 must be in place 180
days from publication. -/
def art5SecurityDeadline : Date := publication.addDays 180

/-- Source: Lei 98/2015 [decreto] art. 5 (vigor 1900-01-01). Implemented on time. -/
def art5OnTime (implementedOn : Date) : Bool := decide (implementedOn ≤ art5SecurityDeadline)

/-- Source: Lei 98/2015 [decreto] art. 6 (vigor 1900-01-01). Both portarias (fees; minimum civil-liability insurance)
are to be approved within 90 days from publication. -/
def art6Deadline : Date := publication.addDays 90

/-- Source: Lei 98/2015 [decreto] art. 6 (vigor 1900-01-01). Both portarias approved by the deadline. -/
def art6OnTime (feesPortaria insurancePortaria : Date) : Bool :=
  decide (feesPortaria ≤ art6Deadline) && decide (insurancePortaria ≤ art6Deadline)

/-- Source: Lei 98/2015 [decreto] art. 7 n.º 1 (vigor 1900-01-01). Last day to request the licence of retailer of used
precious-metal articles: 60 days from entry into force. -/
def art7LicenceRequestDeadline : Date := entryIntoForce.addDays 60

/-- Source: Lei 98/2015 [decreto] art. 7 n.º 1 (vigor 1900-01-01). A dealer in used precious-metal articles (also under a
jeweller-retailer matrícula) who has not requested the licence by the deadline is in breach on `on`. -/
def art7LicenceRequestBreach (dealsInUsed : Bool) (requestedOn : Option Date) (on : Date) : Bool :=
  dealsInUsed && decide (art7LicenceRequestDeadline < on) &&
    (match requestedOn with
     | none => true
     | some d => decide (art7LicenceRequestDeadline < d))

/-- Source: Lei 98/2015 [decreto] art. 7 n.º 2 (vigor 1900-01-01). The 180-day period (for RJOC art. 41 n.º 4) of the
used-metal retailers and pawnbroker houses; the starting date is not stated by the text, so it is an input. -/
def art7Period180 (start : Date) : Date := start.addDays 180

/-- Source: Lei 98/2015 [decreto] art. 7 n.º 3 (vigor 1900-01-01). After the n.º 1 deadline, ASAE or the police may close
and seal premises of operators that are not licensed and have no licensing request in progress. -/
def art7MaySealPremises (licensed pendingApplication : Bool) (on : Date) : Bool :=
  decide (art7LicenceRequestDeadline < on) && !licensed && !pendingApplication

/-- Source: Lei 98/2015 [decreto] art. 7 n.º 5 (vigor 1900-01-01). Reopening may be authorised if the request was filed
within 30 days of the closure and the Contrastaria granted it. -/
def art7MayReopen (closedOn requestFiledOn : Date) (grantedByContrastaria : Bool) : Bool :=
  decide (closedOn ≤ requestFiledOn) && decide (requestFiledOn ≤ closedOn.addDays 30) && grantedByContrastaria

/-- The provisions under which breaking a seal is punished. -/
inductive SealBreakRule where
  | codigoPenalArt356
  | graverProvision
  deriving DecidableEq, Repr

/-- Source: Lei 98/2015 [decreto] art. 7 n.º 6 (vigor 1900-01-01). Breaking the seal is punished under art. 356 of the
Código Penal unless a graver penalty applies under another provision. -/
def art7SealBreakRule (graverPenaltyApplies : Bool) : SealBreakRule :=
  if graverPenaltyApplies then .graverProvision else .codigoPenalArt356

/-! ## Annex: art. 2, 3 -/

/-- Facts for the scope of art. 2 of the RJOC. -/
structure ArticleKind where
  scientificTechnicalDentalOrMedical : Bool
  legalTenderOrOldCoin : Bool
  artistArtefact : Bool
  specialInterestArtefact : Bool
  /-- Used article with a proven age in years, if proven. -/
  usedWithProvenAgeYears : Option Nat
  /-- Raw material for making objects (bars, sheets, foil, blades, wire, bands, tubes). -/
  rawMaterial : Bool
  soldDirectlyToPublic : Bool

/-- Source: Lei 98/2015 [anexo] art. 2 n.º 1 (vigor 2017-11-01). The RJOC applies to all precious-metal articles except
those for scientific, technical, dental or medical use and legal-tender or old coins. -/
def art2InScope (a : ArticleKind) : Bool :=
  !a.scientificTechnicalDentalOrMedical && !a.legalTenderOrOldCoin

/-- Source: Lei 98/2015 [anexo] art. 2 n.º 2 (vigor 2017-11-01). Marking is optional for artists' artefacts, special-interest
artefacts, used articles proven over 50 years old, and raw materials not sold directly to the public. -/
def art2MarkingOptional (a : ArticleKind) : Bool :=
  a.artistArtefact || a.specialInterestArtefact ||
    (match a.usedWithProvenAgeYears with
     | none => false
     | some y => decide (50 < y)) ||
    (a.rawMaterial && !a.soldDirectlyToPublic)

/-- The precious metals, in the decreasing order of preciousness of art. 3 ff). -/
inductive PreciousMetal where
  | platinum
  | gold
  | palladium
  | silver
  deriving DecidableEq, Repr

/-- Source: Lei 98/2015 [anexo] art. 3 ff) (vigor 2017-11-01). Position in the decreasing order of preciousness
(platina, ouro, paládio, prata). -/
def PreciousMetal.rank : PreciousMetal → Nat
  | .platinum => 0
  | .gold => 1
  | .palladium => 2
  | .silver => 3

/-- Source: Lei 98/2015 [anexo] art. 3 c) (vigor 2017-11-01). Artist's artefact: designed, produced and signed by the
artist, single or limited edition, at most 10 % precious metal (per mille of the article here), at most 15 articles
a year, not for personal ornamentation. -/
def isArtistArtefact (designedProducedSignedByArtist uniqueOrLimitedEdition forPersonalOrnament : Bool)
    (preciousSharePermille articlesPerYear : Nat) : Bool :=
  designedProducedSignedByArtist && uniqueOrLimitedEdition && !forPersonalOrnament &&
    decide (preciousSharePermille ≤ 100) && decide (articlesPerYear ≤ 15)

/-- Source: Lei 98/2015 [anexo] art. 3 f) (vigor 2017-11-01). Special-interest artefact, adopted reading: recognised
archaeological, historical or artistic merit, and made before 1882 or bearing marks of extinct municipal
contrastes. -/
def specialInterestA (recognisedMerit : Bool) (madeInYear : Nat) (extinctMunicipalMarks : Bool) : Bool :=
  recognisedMerit && (decide (madeInYear < 1882) || extinctMunicipalMarks)

/-- Source: Lei 98/2015 [anexo] art. 3 f) (vigor 2017-11-01). Alternative reading: merit and pre-1882, or (without need
of merit) bearing marks of extinct municipal contrastes. -/
def specialInterestB (recognisedMerit : Bool) (madeInYear : Nat) (extinctMunicipalMarks : Bool) : Bool :=
  (recognisedMerit && decide (madeInYear < 1882)) || extinctMunicipalMarks

/-- The base on which an article is coated or plated. -/
inductive CoatingBase where
  | preciousOfLegalToque
  | preciousBelowLegalToque
  | commonMetal
  deriving DecidableEq, Repr

/-- Source: Lei 98/2015 [anexo] art. 3 h) (vigor 2017-11-01). A coated or plated article is a precious-metal article
if the base is a precious metal of legal toque; it is not if the base is common metal; the text is silent for a
precious base below the legal toque (`none`). -/
def coatedIsPreciousArtefact : CoatingBase → Option Bool
  | .preciousOfLegalToque => some true
  | .commonMetal => some false
  | .preciousBelowLegalToque => none

/-- Source: Lei 98/2015 [anexo] art. 3 nn) e oo) (vigor 2017-11-01). The toque (per mille by weight of the alloy) of an
article reaches the legal toque (minimum content): `metal / alloy ≥ legal / 1000`, by cross-multiplication. -/
def meetsLegalToque (metalWeightMg alloyWeightMg legalToquePermille : Nat) : Bool :=
  decide (legalToquePermille * alloyWeightMg ≤ metalWeightMg * 1000)

/-! ## Annex: art. 9 -/

/-- Source: Lei 98/2015 [anexo] art. 9 n.º 4 (vigor 2021-07-28). Weight limit in mg for exemption from the contrastaria
mark: 0,5 g platinum or gold; 2 g silver; none for palladium. -/
def art9ExemptionLimitMg : PreciousMetal → Option Nat
  | .platinum => some 500
  | .gold => some 500
  | .silver => some 2000
  | .palladium => none

/-- Source: Lei 98/2015 [anexo] art. 9 n.º 4 e 5 (vigor 2021-07-28). Exempt from the contrastaria mark: every precious
metal of the article is under its limit, the weight being the total of all metals (precious or not), excluding
non-metallic materials. -/
def art9Exempt (metals : List PreciousMetal) (totalMetalWeightMg : Nat) : Bool :=
  !metals.isEmpty && metals.all (fun m =>
    match art9ExemptionLimitMg m with
    | some l => decide (totalMetalWeightMg ≤ l)
    | none => false)

/-- Source: Lei 98/2015 [anexo] art. 9 n.º 1 (vigor 2021-07-28). Before placing on the national market a contrastaria mark
and mark of toque are required, unless marking is optional (art. 2 n.º 2) or the article is exempt (n.º 4). -/
def art9MarkRequired (optionalMarking : Bool) (metals : List PreciousMetal) (totalMetalWeightMg : Nat) : Bool :=
  !optionalMarking && !art9Exempt metals totalMetalWeightMg

/-- Source: Lei 98/2015 [anexo] art. 9 n.º 6 (vigor 2021-07-28). Placing an unmarked article on the market where marking is
required is a very grave economic offence. -/
def art9Offence (optionalMarking : Bool) (metals : List PreciousMetal) (totalMetalWeightMg : Nat)
    (marked placedOnMarket : Bool) : Option Gravity :=
  if placedOnMarket && art9MarkRequired optionalMarking metals totalMetalWeightMg && !marked
  then some .muitoGrave else none

/-- Source: Lei 98/2015 [anexo] art. 9 n.º 4 (vigor 2021-07-28). An exempt article must still meet the technical
requirements and carry the mark of responsibility. -/
def art9ExemptArticleCompliant (meetsTechnicalRequirements hasResponsibilityMark : Bool) : Bool :=
  meetsTechnicalRequirements && hasResponsibilityMark

/-! ## Annex: art. 12 -/

/-- A request to deposit foreign marks of responsibility (art. 12 n.º 2). -/
structure DepositRequest where
  applicantIdentified : Bool
  certifiedProofOfRegistrationInOrigin : Bool
  metalPlates : Nat

/-- Source: Lei 98/2015 [anexo] art. 12 n.º 2 (vigor 2021-07-28). A request is complete with the identification (or copy
of the constitution), the certified proof of registration in the country of origin, and two metal plates. -/
def DepositRequest.complete (r : DepositRequest) : Bool :=
  r.applicantIdentified && r.certifiedProofOfRegistrationInOrigin && decide (2 ≤ r.metalPlates)

/-- Source: Lei 98/2015 [anexo] art. 12 n.º 1 (vigor 2021-07-28). An EU/EEA entity with marks registered at origin that
wants to sell in Portugal or have articles marked there must ask for the deposit of the marks. -/
def art12DepositRequired (establishedInEUorEEA registeredAtOrigin wantsToSellInPT wantsToMarkInPT : Bool) : Bool :=
  establishedInEUorEEA && registeredAtOrigin && (wantsToSellInPT || wantsToMarkInPT)

/-- Source: Lei 98/2015 [anexo] art. 12 n.º 3 (vigor 2021-07-28). The deposit can only be accepted for designs that cannot
be confused with the Portuguese contrastaria marks. -/
def art12CanAccept (r : DepositRequest) (confusableWithContrastariaMarks : Bool) : Bool :=
  r.complete && !confusableWithContrastariaMarks

/-- The analysis of the request takes 20 days (counted from the request).

Source: Lei 98/2015 [anexo] art. 12 n.º 4 (vigor 2021-07-28); Lei 98/2015 [anexo] art. 108 n.º 1
(vigor 2017-11-01). -/
def art12AnalysisDeadline (requestedOn : Date) : Date := fimPrazo requestedOn 20

/-- Source: Lei 98/2015 [anexo] art. 12 n.º 5 (vigor 2021-07-28). Not requesting a required deposit is a very grave
economic offence. -/
def art12Offence (required requested : Bool) : Option Gravity :=
  if required && !requested then some .muitoGrave else none

/-! ## Annex: art. 15 and 15-A -/

/-- Source: Lei 98/2015 [anexo] art. 15 n.º 1 (vigor 2021-07-28). Minimum toque (per mille) of each precious metal of a
special-interest artefact whose marking is requested: 750 if marked with punches of extinct municipal contrastes,
375 otherwise (reading A). -/
def art15MinToque (extinctMunicipalMarks : Bool) : Nat := if extinctMunicipalMarks then 750 else 375

/-- Source: Lei 98/2015 [anexo] art. 15 n.º 1 (vigor 2021-07-28). Marking is allowed when every precious metal that enters
the composition reaches the minimum toque (reading A). -/
def art15MarkingAllowed (extinctMunicipalMarks : Bool) (toques : List Nat) : Bool :=
  toques.all (fun t => decide (art15MinToque extinctMunicipalMarks ≤ t))

/-- Source: Lei 98/2015 [anexo] art. 15 n.º 1 (vigor 2021-07-28). Reading B: a) and b) are two cumulative permissions,
so any toque of at least 375 is allowed. -/
def art15MarkingAllowedB (_extinctMunicipalMarks : Bool) (toques : List Nat) : Bool :=
  toques.all (fun t => decide (375 ≤ t))

/-- Source: Lei 98/2015 [anexo] art. 15 n.º 2 (vigor 2021-07-28). Marking can be refused only on grounds other than
accessories of presumed original application or repair solder that does not notably affect the merit. -/
def art15MarkingMayBeRefused (otherGround _accessoryOrRepairNotAffectingMerit : Bool) : Bool :=
  otherGround

/-- Source: Lei 98/2015 [anexo] art. 15 n.º 3 (vigor 2021-07-28). Breach of n.º 1 is a very grave economic offence. -/
def art15Offence (marked markingAllowed : Bool) : Option Gravity :=
  if marked && !markingAllowed then some .muitoGrave else none

/-- Source: Lei 98/2015 [anexo] art. 15-A n.º 2 (vigor 2017-11-01). Approximate toque (per mille, tolerance 10) available,
on request, for used articles proven to be over 50 years old: gold 800, silver 833, gold watches, glasses and
spectacle frames 750, platinum 500; none for palladium. -/
def art15AApproxToque (metal : PreciousMetal) (watchOrSpectacles : Bool) : Option Nat :=
  match metal with
  | .gold => if watchOrSpectacles then some 750 else some 800
  | .silver => some 833
  | .platinum => some 500
  | .palladium => none

/-- Source: Lei 98/2015 [anexo] art. 15-A n.º 1 e 2 (vigor 2017-11-01). A used article's toque is accepted if it reaches
the legal toque of art. 14 (an input), or, for an article proven over 50 years old and on request, is within 10 of the
approximate toque of its metal. -/
def art15AToqueAccepted (art14Legal : Nat) (metal : PreciousMetal) (watchOrSpectacles : Bool)
    (provenAgeYears : Option Nat) (requested : Bool) (toque : Nat) : Bool :=
  decide (art14Legal ≤ toque) ||
    (requested &&
      (match provenAgeYears with
       | none => false
       | some y => decide (50 < y)) &&
      (match art15AApproxToque metal watchOrSpectacles with
       | none => false
       | some n => decide (toque ≤ n + 10) && decide (n ≤ toque + 10)))

/-! ## Annex: art. 28 -/

/-- The Contrastaria has 15 days to approve the design; requests for clarification or a new design
(`pauses`: request date, receipt date) interrupt the period. Reading S: suspension, the elapsed
days still count.

Source: Lei 98/2015 [anexo] art. 28 n.º 4 (vigor 2021-07-28); Lei 98/2015 [anexo] art. 108 n.º 1
(vigor 2017-11-01). -/
def art28DesignDeadlineSuspension (submitted : Date) (pauses : List (Date × Date)) : Date :=
  let pausa (p : Date × Date) := diasUteisEntre (p.1.addDays 1) (p.2.addDays 1)
  fimPrazo submitted (15 + (pauses.map pausa).sum)

/-- Reading R of the same interruption: the 15 days restart at the receipt of the last
clarification or new design.

Source: Lei 98/2015 [anexo] art. 28 n.º 4 (vigor 2021-07-28); Lei 98/2015 [anexo] art. 108 n.º 1
(vigor 2017-11-01). -/
def art28DesignDeadlineRestart (submitted : Date) (pauses : List (Date × Date)) : Date :=
  match pauses.getLast? with
  | none => fimPrazo submitted 15
  | some p => fimPrazo p.2 15

/-- The Contrastaria has 10 days to confirm that the support reproduces the approved design
faithfully and clearly (counted from presentation of the support).

Source: Lei 98/2015 [anexo] art. 28 n.º 6 (vigor 2021-07-28); Lei 98/2015 [anexo] art. 108 n.º 1
(vigor 2017-11-01). -/
def art28SupportDeadline (presentedOn : Date) : Date := fimPrazo presentedOn 10

/-- A change of the declared data must be communicated to the Contrastaria within 30 days after
the change.

Source: Lei 98/2015 [anexo] art. 28 n.º 9 (vigor 2021-07-28); Lei 98/2015 [anexo] art. 108 n.º 1
(vigor 2017-11-01). -/
def art28ChangeDeadline (changedOn : Date) : Date := fimPrazo changedOn 30

/-- Source: Lei 98/2015 [anexo] art. 28 n.º 13 e 14 (vigor 2021-07-28). Using an unapproved mark or unregistered support is a
very grave economic offence; not communicating a change on time is a grave one. -/
def art28Offences (usesUnapprovedMark usesUnregisteredSupport changeCommunicatedLate : Bool) : List Gravity :=
  (if usesUnapprovedMark || usesUnregisteredSupport then [Gravity.muitoGrave] else []) ++
    (if changeCommunicatedLate then [Gravity.grave] else [])

/-! ## Annex: art. 30 -/

/-- The crimes listed in art. 30 n.º 2 b). -/
inductive Crime where
  | patrimonio
  | traficoMetaisOuGemas
  | associacaoCriminosa
  | traficoEstupefacientes
  | branqueamento
  | corrupcao
  | falsificacao
  | traficoInfluencia
  | tributarioOuAduaneiroRGIT
  | burla
  | fraudeMarca
  | contrafacaoOuUsoIlegalMarca
  deriving DecidableEq, Repr

/-- A conviction of an operator, manager, director or administrator. -/
structure Conviction where
  /-- The crime if it is one of the listed ones. -/
  crime : Option Crime
  /-- Maximum of the penalty of imprisonment, in months. -/
  maxPenaltyMonths : Nat
  finalJudgment : Bool
  /-- Criminal-record entry definitively cancelled (n.º 4). -/
  recordDefinitivelyCancelled : Bool

/-- Source: Lei 98/2015 [anexo] art. 30 n.º 2 b) e 4 (vigor 2017-11-01). A conviction makes the operator unfit if it is
final, for a listed crime punishable with more than six months, and not definitively cancelled from the record. -/
def Conviction.disqualifies (c : Conviction) : Bool :=
  c.crime.isSome && decide (6 < c.maxPenaltyMonths) && c.finalJudgment && !c.recordDefinitivelyCancelled

/-- Standing of one person (operator, administrator, director or manager). -/
structure Standing where
  insolvencyDeclaredOn : Option Date
  inLiquidationDissolutionOrAnalogous : Bool
  insolvencyProcessPending : Bool
  coveredBySpecialRecoveryPlan : Bool
  convictions : List Conviction

/-- Source: Lei 98/2015 [anexo] art. 30 n.º 2 (vigor 2017-11-01). One person is personally unfit if the insolvency
circumstances of a) hold (and not under a special recovery plan: insolvency declared in the last five years,
liquidation or similar, or a pending process), or any conviction of b) disqualifies. -/
def Standing.personallyUnfit (s : Standing) (on : Date) : Bool :=
  ((match s.insolvencyDeclaredOn with
    | none => false
    | some d => decide (on.key ≤ (addYears d 5).key)) ||
    s.inLiquidationDissolutionOrAnalogous || s.insolvencyProcessPending) && !s.coveredBySpecialRecoveryPlan ||
  s.convictions.any Conviction.disqualifies

/-- Source: Lei 98/2015 [anexo] art. 30 n.º 1 e 3 (vigor 2017-11-01). An operator is unfit if it is personally unfit or
if any of its administrators, directors or managers is. -/
def operatorUnfit (op : Standing) (managers : List Standing) (on : Date) : Bool :=
  op.personallyUnfit on || managers.any (fun m => m.personallyUnfit on)

/-- Source: Lei 98/2015 [anexo] art. 30 n.º 5 (vigor 2017-11-01). If the unfitness arises later, the title lapses as of the
date of the circumstance. -/
def art30TitleLapse (nowUnfit : Bool) (circumstanceDate : Date) : Option Date :=
  if nowUnfit then some circumstanceDate else none

/-! ## Annex: art. 31, 32, 34, 36 -/

/-- Source: Lei 98/2015 [anexo] art. 31 n.º 1 (vigor 2021-07-28). The right to use a mark of responsibility lasts 10 years
from approval (or last renewal). -/
def art31RightExpiry (grantedOrRenewedOn : Date) : Date := addYears grantedOrRenewedOn 10

/-- Source: Lei 98/2015 [anexo] art. 31 n.º 1 e 3 (vigor 2021-07-28). Use of the mark on `on` is lawful only up to the
expiry; use after that without renewal is a very grave economic offence. -/
def art31Offence (grantedOrRenewedOn on : Date) : Option Gravity :=
  if (art31RightExpiry grantedOrRenewedOn).key < on.key then some .muitoGrave else none

/-- Source: Lei 98/2015 [anexo] art. 31 n.º 2 (vigor 2021-07-28). The renewal request must come with a written declaration
under honour that all the conditions of approval still hold. -/
def art31RenewalInstructed (declarationUnderHonour : Bool) : Bool := declarationUnderHonour

/-- Source: Lei 98/2015 [anexo] art. 32 n.º 3 e 5 (vigor 2021-07-28). After voluntary cessation, the registry of the mark
may be kept for at most five years if the holder owes nothing to the State and the Contrastaria grants it. -/
def art32RegistryKept (ceasedOn on : Date) (owesStateAnything grantedByContrastaria : Bool) : Bool :=
  grantedByContrastaria && !owesStateAnything && decide (on.key ≤ (addYears ceasedOn 5).key)

/-- Source: Lei 98/2015 [anexo] art. 32 n.º 5 (vigor 2021-07-28). Resuming the activity during the registry period allows a
request to renew authorisation of use. -/
def art32MayRequestRenewal (ceasedOn resumedOn : Date) (registryWasKept : Bool) : Bool :=
  registryWasKept && decide (resumedOn.key ≤ (addYears ceasedOn 5).key)

/-- Source: Lei 98/2015 [anexo] art. 32 n.º 7 (vigor 2021-07-28). Keeping one mark for two activities without having
requested it (n.º 1), or not annotating a change of name (n.º 2), is a very grave economic offence. -/
def art32Offence (singleMarkWithoutRequest changeOfNameNotAnnotated : Bool) : Option Gravity :=
  if singleMarkWithoutRequest || changeOfNameNotAnnotated then some .muitoGrave else none

/-- Heirs have 60 days from the death or dissolution to ask for transfer of the mark or precarious
possession.

Source: Lei 98/2015 [anexo] art. 34 n.º 1 (vigor 2021-07-28); Lei 98/2015 [anexo] art. 108 n.º 1
(vigor 2017-11-01). -/
def art34RequestDeadline (deathOrDissolution : Date) : Date :=
  fimPrazo deathOrDissolution 60

/-- Source: Lei 98/2015 [anexo] art. 34 n.º 1 (vigor 2021-07-28). Only a duly habilitated heir with the consent of the other
heirs may ask. -/
def art34MayRequest (heirHabilitated consentOfOtherHeirs : Bool) : Bool := heirHabilitated && consentOfOtherHeirs

/-- Source: Lei 98/2015 [anexo] art. 34 n.º 3 (vigor 2021-07-28). Precarious possession is at most 150 days, plus at most
three extensions authorised by the Contrastaria up to 420 days in total. -/
def art34PossessionLawful (daysHeld extensionsGranted authorisedTotalDays : Nat) : Bool :=
  decide (daysHeld ≤ 150) ||
    (decide (1 ≤ extensionsGranted) && decide (extensionsGranted ≤ 3) && decide (authorisedTotalDays ≤ 420) &&
      decide (daysHeld ≤ authorisedTotalDays))

/-- Source: Lei 98/2015 [anexo] art. 34 n.º 5 e 6 (vigor 2021-07-28). Possession beyond the 150 days without valid
extension is leve (first part of n.º 3); use beyond the maximum possible extension (420 days in total) is muito
grave. -/
def art34PossessionOffence (daysHeld extensionsGranted authorisedTotalDays : Nat) : Option Gravity :=
  if 420 < daysHeld then some .muitoGrave
  else if art34PossessionLawful daysHeld extensionsGranted authorisedTotalDays then none
  else some .leve

/-- The punch must be reformed within 10 days of the Contrastaria's communication that it is
barely legible.

Source: Lei 98/2015 [anexo] art. 36 n.º 2 (vigor 2017-11-01); Lei 98/2015 [anexo] art. 108 n.º 1
(vigor 2017-11-01). -/
def art36ReformDeadline (communicatedOn : Date) : Date := fimPrazo communicatedOn 10

/-! ## Annex: art. 41, 43 -/

/-- The operators of art. 41. -/
inductive Operator where
  | armazenista
  | prestamista
  | retalhistaOurivesaria
  | retalhistaCompraVendaUsado
  | artista
  | ensaiadorFundidor
  | industrialOurivesaria
  deriving DecidableEq, Repr

/-- How an operator starts the activity. -/
inductive Regime where
  | mcpChefeContrastaria
  | sir
  deriving DecidableEq, Repr

/-- Source: Lei 98/2015 [anexo] art. 41 n.º 1 e 4 (vigor 2021-07-28). Armazenista, prestamista, retalhista de ourivesaria and
retalhista de compra e venda de usado file a mera comunicação prévia with the head of the Contrastaria; artista,
ensaiador-fundidor and industrial are under the SIR. -/
def art41Regime : Operator → Regime
  | .armazenista => .mcpChefeContrastaria
  | .prestamista => .mcpChefeContrastaria
  | .retalhistaOurivesaria => .mcpChefeContrastaria
  | .retalhistaCompraVendaUsado => .mcpChefeContrastaria
  | .artista => .sir
  | .ensaiadorFundidor => .sir
  | .industrialOurivesaria => .sir

/-- Source: Lei 98/2015 [anexo] art. 41 n.º 6 (vigor 2021-07-28). The ensaiador-fundidor's mera comunicação prévia depends on
a technical manager, a mark of responsibility and the punches of the metals and toques. -/
def art41EnsaiadorFundidorMayStart (technicalManager markOfResponsibility punchesForMetalsAndToques : Bool) : Bool :=
  technicalManager && markOfResponsibility && punchesForMetalsAndToques

/-- Occasional participation in a national fair or exhibition requires notice to INCM and ASAE 15
working days in advance, counted back from the start of the fair, and at most 30 days a year.

Source: Lei 98/2015 [anexo] art. 41 n.º 7 (vigor 2021-07-28); Lei 98/2015 [anexo] art. 108 n.º 1
(vigor 2017-11-01). -/
def art41FairParticipationOk (noticeGivenOn fairStart : Date) (fairDaysInYear : Nat) : Bool :=
  decide (15 ≤ diasUteisEntre noticeGivenOn fairStart) && decide (fairDaysInYear ≤ 30)

/-- Other reading of the 15 days: continuous days, counted back from the start of the fair.

Source: Lei 98/2015 [anexo] art. 41 n.º 7 (vigor 2021-07-28). -/
def art41FairParticipationOkContinuous (noticeGivenOn fairStart : Date) (fairDaysInYear : Nat) :
    Bool :=
  decide (noticeGivenOn.addDays 15 ≤ fairStart) && decide (fairDaysInYear ≤ 30)

/-- For a fair that starts on Monday 23 March 2026, notice is due by 2 March in working days and
by 8 March in continuous days. -/
theorem art41_notice_readings_differ :
    art41FairParticipationOk ⟨2026, 3, 2⟩ ⟨2026, 3, 23⟩ 5 = true ∧
      art41FairParticipationOk ⟨2026, 3, 3⟩ ⟨2026, 3, 23⟩ 5 = false ∧
      art41FairParticipationOkContinuous ⟨2026, 3, 8⟩ ⟨2026, 3, 23⟩ 5 = true := by
  decide +kernel

/-- Source: Lei 98/2015 [anexo] art. 41 n.º 8 (vigor 2021-07-28). Operators from another EU/EEA State are subject to the same
fair rule when selling occasionally under freedom to provide services and legally established there with proof. -/
def art41ForeignOperatorSubjectToFairRule (occasionalFreeProvision legallyEstablishedWithProof : Bool) : Bool :=
  occasionalFreeProvision && legallyEstablishedWithProof

/-- Source: Lei 98/2015 [anexo] art. 41 n.º 9 (vigor 2021-07-28). Breach of n.º 1, 2, 3, 5, 6, 7 or 8 is a very grave
economic offence. -/
def art41Offence (breached : Bool) : Option Gravity := if breached then some .muitoGrave else none

/-- A change of the elements of the title is communicated within 30 working days after it occurs;
late communication is a leve economic offence.

Source: Lei 98/2015 [anexo] art. 43 n.º 1 e 5 (vigor 2021-07-28); Lei 98/2015 [anexo] art. 108 n.º
1 (vigor 2017-11-01). -/
def art43ChangeDeadline (occurredOn : Date) : Date := fimPrazo occurredOn 30

/-- Source: Lei 98/2015 [anexo] art. 43 n.º 5 (vigor 2021-07-28). Late communication of a change: leve. -/
def art43Offence (occurredOn communicatedOn : Date) : Option Gravity :=
  if (art43ChangeDeadline occurredOn).key < communicatedOn.key then some .leve else none

/-- A change on 2 March 2026 may be communicated until 14 April: on 10 April there is no offence. In
continuous days, the period would end on 1 April. -/
theorem art43_change_working_days :
    art43ChangeDeadline ⟨2026, 3, 2⟩ = ⟨2026, 4, 14⟩ ∧
      art43Offence ⟨2026, 3, 2⟩ ⟨2026, 4, 10⟩ = none ∧
      art43Offence ⟨2026, 3, 2⟩ ⟨2026, 4, 15⟩ = some .leve := by
  decide +kernel

/-- Source: Lei 98/2015 [anexo] art. 43 n.º 2 (vigor 2021-07-28). The Contrastaria cancels of its own motion the activity upon
cessation for tax purposes, final conviction for a crime related to the activity, unfitness (art. 30), or any
unmet legal requirement. -/
def art43MustCancel (ceasedForTax convictedRelatedCrime unfit requirementUnmet : Bool) : Bool :=
  ceasedForTax || convictedRelatedCrime || unfit || requirementUnmet

/-! ## Annex: art. 47 -/

/-- What was appraised, for the tolerances of art. 47 n.º 5. -/
inductive AppraisedItem where
  | bar
  | artefactWithoutGems
  | gemsOrArtefactsSetWithGems
  deriving DecidableEq, Repr

/-- Source: Lei 98/2015 [anexo] art. 47 n.º 5 (vigor 2021-07-28). Tolerance in milli-percent: 1 % bars, 10 % artefacts
without gemological materials, 20 % gems or artefacts with them set. -/
def art47Tolerance : AppraisedItem → Rate
  | .bar => 1000
  | .artefactWithoutGems => 10000
  | .gemsOrArtefactsSetWithGems => 20000

/-- Source: Lei 98/2015 [anexo] art. 47 n.º 5 (vigor 2021-07-28). The appraised value is within tolerance of the true
value: `|appraised - actual| * 100000 ≤ tolerance * actual` (exact, in cents). -/
def art47WithinTolerance (item : AppraisedItem) (appraised actual : Cents) : Bool :=
  decide ((if appraised ≥ actual then appraised - actual else actual - appraised) * 100000 ≤ art47Tolerance item * actual)

/-- Source: Lei 98/2015 [anexo] art. 47 n.º 4 (vigor 2021-07-28). The appraiser answers to the injured party for errors in
the appraisal and for deviations beyond the tolerances. -/
def art47AppraiserLiable (errorMade : Bool) (item : AppraisedItem) (appraised actual : Cents) : Bool :=
  errorMade || !art47WithinTolerance item appraised actual

/-- The elements of the electronic register of appraisals of art. 47 n.º 2 c). -/
structure AppraisalRecord where
  sequentialNumber : Option Nat
  designation : Option String
  quality : Option String
  quantity : Option Nat
  weight : Option Nat
  gemologicalMaterials : Option String
  presenterNameAndAddress : Option String
  valueAssessed : Option Cents
  feeCharged : Option Cents

/-- Source: Lei 98/2015 [anexo] art. 47 n.º 2 c) (vigor 2021-07-28). A register entry is complete if it has all nine
elements. -/
def AppraisalRecord.complete (r : AppraisalRecord) : Bool :=
  r.sequentialNumber.isSome && r.designation.isSome && r.quality.isSome && r.quantity.isSome && r.weight.isSome &&
    r.gemologicalMaterials.isSome && r.presenterNameAndAddress.isSome && r.valueAssessed.isSome &&
    r.feeCharged.isSome

/-- Who may ask for the register. -/
inductive Requester where
  | chefeContrastaria
  | policeAuthority
  | asae
  | other
  deriving DecidableEq, Repr

/-- Source: Lei 98/2015 [anexo] art. 47 n.º 3 (vigor 2021-07-28). The register must be made available to the head of the
Contrastaria, the police and ASAE when asked. -/
def art47MustProvideRegister : Requester → Bool
  | .other => false
  | _ => true

/-- Source: Lei 98/2015 [anexo] art. 47 n.º 2, 6 e 7 (vigor 2021-07-28). Not issuing certificates (a) or appraising unmarked
bars (d) is leve; not keeping the register (c) is grave. -/
def art47Offences (notIssuingCertificates appraisedUnmarkedBar noRegisterKept : Bool) : List Gravity :=
  (if notIssuingCertificates || appraisedUnmarkedBar then [Gravity.leve] else []) ++
    (if noRegisterKept then [Gravity.grave] else [])

/-! ## Annex: art. 62, 65 -/

/-- Information the consumer must be given (art. 62 n.º 4). -/
inductive Indication where
  | metalsAndToques
  | weight
  | gemTypes
  | countryOfToque
  | compositeNote
  | coatedOnCommonMetalNote
  | commonMetalNote
  | usedNote
  deriving DecidableEq, Repr

/-- Facts about an article exposed for sale. -/
structure Exhibit where
  legallyMarked : Bool
  hasGemologicalMaterials : Bool
  countryKnown : Bool
  composite : Bool
  coatedOnCommonMetal : Bool
  commonMetalWatchBraceletOrChain : Bool
  used : Bool

/-- Source: Lei 98/2015 [anexo] art. 62 n.º 4 (vigor 2021-07-28). The indications required for an article: metals and
toques, weight, gem types (if present), country of toques (if known), and the notes for composite, coated, common
metal watch bracelets or chains, and used articles. -/
def Exhibit.required (e : Exhibit) : List Indication :=
  [Indication.metalsAndToques, Indication.weight] ++
    (if e.hasGemologicalMaterials then [Indication.gemTypes] else []) ++
    (if e.countryKnown then [Indication.countryOfToque] else []) ++
    (if e.composite then [Indication.compositeNote] else []) ++
    (if e.coatedOnCommonMetal then [Indication.coatedOnCommonMetalNote] else []) ++
    (if e.commonMetalWatchBraceletOrChain then [Indication.commonMetalNote] else []) ++
    (if e.used then [Indication.usedNote] else [])

/-- Source: Lei 98/2015 [anexo] art. 62 n.º 4 (vigor 2021-07-28). All required indications are given immediately, on
paper or electronically, without being asked. -/
def Exhibit.indicationsOk (e : Exhibit) (provided : List Indication) (immediatelyWithoutRequest : Bool) : Bool :=
  immediatelyWithoutRequest && e.required.all (fun i => provided.contains i)

/-- Source: Lei 98/2015 [anexo] art. 62 n.º 3 (vigor 2021-07-28). Articles are exposed for sale if accessible to the
consumer in a selling place, or in transit when the inspector can conclude they are for sale. -/
def art62Exposed (accessibleInSellingPlace inTransitInspectorConcludesForSale : Bool) : Bool :=
  accessibleInSellingPlace || inTransitInspectorConcludesForSale

/-- Source: Lei 98/2015 [anexo] art. 62 n.º 7 (vigor 2021-07-28). Exemption from the loupe and scale duty, adopted reading:
artists, and retailers who sell exclusively special-interest and proven over-50-year used articles. -/
def art62ExemptFromLoupeAndScale (isArtist isRetailer sellsOnlySpecialInterestOrOld : Bool) : Bool :=
  isArtist || (isRetailer && sellsOnlySpecialInterestOrOld)

/-- Source: Lei 98/2015 [anexo] art. 62 n.º 7 (vigor 2021-07-28). Alternative reading: the exclusivity condition applies to
artists as well. -/
def art62ExemptFromLoupeAndScaleB (isArtist isRetailer sellsOnlySpecialInterestOrOld : Bool) : Bool :=
  (isArtist || isRetailer) && sellsOnlySpecialInterestOrOld

/-- Source: Lei 98/2015 [anexo] art. 62 n.º 1, 2, 4, 6 e 8 a 10 (vigor 2021-07-28). Offences at a point of sale: exposing
unmarked articles or missing indications is muito grave; lacking loupe and metrologically controlled scale (unless
exempt) is grave; mixing new and used articles without separate display is leve. -/
def art62Offences (e : Exhibit) (provided : List Indication) (immediatelyWithoutRequest : Bool)
    (hasLoupeAndScale exempt mixedNewAndUsed displayedSeparately : Bool) : List Gravity :=
  (if !e.legallyMarked || !e.indicationsOk provided immediatelyWithoutRequest then [Gravity.muitoGrave] else []) ++
    (if !hasLoupeAndScale && !exempt then [Gravity.grave] else []) ++
    (if mixedNewAndUsed && !displayedSeparately then [Gravity.leve] else [])

/-- Source: Lei 98/2015 [anexo] art. 65 n.º 1 (vigor 2021-07-28). Auction of used articles is allowed if they are legally
marked (unless optional marking or the art. 11 n.º 4 and 5 exceptions apply), a loupe and a metrologically
controlled scale are available (unless exempt), and the art. 63 information is available. -/
def art65Permitted (legallyMarked markingExcepted loupeAndScaleAvailable exemptFromLoupeAndScale
    art63InformationAvailable : Bool) : Bool :=
  (legallyMarked || markingExcepted) && (loupeAndScaleAvailable || exemptFromLoupeAndScale) && art63InformationAvailable

/-- Source: Lei 98/2015 [anexo] art. 65 n.º 2 (vigor 2021-07-28). Auctions by pawnbrokers and auctioneers must be notified
to ASAE and INCM at least 20 consecutive days before the date. -/
def art65NoticeOk (notifiedOn auctionOn : Date) : Bool := decide (notifiedOn.addDays 20 ≤ auctionOn)

/-- Parties around an auction. -/
inductive AuctionParty where
  | leiloeiro
  | proprietario
  | other
  deriving DecidableEq, Repr

/-- Source: Lei 98/2015 [anexo] art. 65 n.º 3 (vigor 2021-07-28). The auctioneer and the owner are jointly liable for asking
the Contrastaria to test and mark the unmarked goods. -/
def art65MustRequestMarking : AuctionParty → Bool
  | .other => false
  | _ => true

/-- How goods are put up for auction. -/
inductive LotKind where
  | individual
  | identicalPiecesSet
  | pawnLot (contracts : Nat)
  deriving DecidableEq, Repr

/-- Source: Lei 98/2015 [anexo] art. 65 n.º 7 (vigor 2021-07-28). Goods are auctioned individually or as an individualised
set of identical pieces, or, in a sale of pledges, in lots of at most six pledge contracts. -/
def art65LotOk : LotKind → Bool
  | .individual => true
  | .identicalPiecesSet => true
  | .pawnLot n => decide (n ≤ 6)

/-- Source: Lei 98/2015 [anexo] art. 65 n.º 5 (vigor 2021-07-28). The listing must show metal and toque, nature, weight,
starting bid and other essential characteristics, on paper or electronically. -/
def art65ListingComplete (metalAndToque nature weight startingBid otherEssential : Bool) : Bool :=
  metalAndToque && nature && weight && startingBid && otherEssential

/-- Source: Lei 98/2015 [anexo] art. 65 n.º 10 e 11 (vigor 2021-07-28). Breach of n.º 1, 2, 5, 7, 8 or 9 is grave; breach of
n.º 3 is leve. -/
def art65Offences (breachedGrave breachedN3 : Bool) : List Gravity :=
  (if breachedGrave then [Gravity.grave] else []) ++ (if breachedN3 then [Gravity.leve] else [])

/-! ## Theorems -/

/-- Finding that depends on the reading: the art. 3 deadline (60 days from publication) ends before
the law enters into force (90 days). No defect if art. 3 is a period to prepare, or if it runs from
the entry into force. -/
theorem art3_deadline_precedes_entry_into_force : art3Deadline < entryIntoForce := by decide

/-- In the same literal reading, the licence deadline of art. 3 is 30 days before entry into force,
and the offence of art. 3 can be established on days when the law is not yet in force. -/
theorem art3_offence_before_entry_into_force :
    ∃ d : Date, art3VeryGraveOffence ⟨true, true, none⟩ d = true ∧ inForce d = false :=
  ⟨publication.addDays 70, by decide, by decide⟩

/-- Art. 5 and art. 6 lie on the other side: art. 5's 180 days end after entry into force; art. 6's 90 days end on it. -/
theorem art5_art6_vs_entry : entryIntoForce < art5SecurityDeadline ∧ art6Deadline = entryIntoForce := by decide

/-- The art. 4 n.º 2 reassessment deadline is 270 days after publication. -/
theorem art4_deadline_from_publication : art4ReassessmentDeadline = publication.addDays 270 := by decide

/-- Art. 3 f) readings differ: a pre-1882 piece without recognised merit but with extinct municipal marks. -/
theorem specialInterest_readings_differ :
    specialInterestA false 1900 true = false ∧ specialInterestB false 1900 true = true := by decide

/-- Art. 9: palladium articles are never exempt, whatever the weight. -/
theorem art9_palladium_never_exempt (ms : List PreciousMetal) (w : Nat) (h : PreciousMetal.palladium ∈ ms) :
    art9Exempt ms w = false := by
  unfold art9Exempt
  have : ms.all (fun m => match art9ExemptionLimitMg m with
      | some l => decide (w ≤ l)
      | none => false) = false := by
    rw [Bool.eq_false_iff]
    intro hall
    have := List.all_eq_true.mp hall _ h
    simp [art9ExemptionLimitMg] at this
  simp [this]

/-- Art. 9: exemption is monotone in the weight: a lighter article of the same metals is exempt if a heavier one is. -/
theorem art9_exempt_mono (ms : List PreciousMetal) (w w' : Nat) (hw : w' ≤ w) (h : art9Exempt ms w = true) :
    art9Exempt ms w' = true := by
  unfold art9Exempt at *
  simp only [Bool.and_eq_true, List.all_eq_true] at *
  refine ⟨h.1, fun m hm => ?_⟩
  have := h.2 m hm
  cases m <;> simp [art9ExemptionLimitMg] at * <;> omega

/-- Art. 9: a 1 g gold article is never exempt, a 1 g silver article is. -/
theorem art9_gold_1g_vs_silver_1g :
    art9Exempt [.gold] 1000 = false ∧ art9Exempt [.silver] 1000 = true := by decide

/-- Art. 9: an article of gold and silver of 1 g is not exempt although silver alone would be (the stricter limit
governs under the adopted reading). -/
theorem art9_mixed_stricter_limit : art9Exempt [.gold, .silver] 1000 = false := by decide

/-- Art. 15: under reading B a toque of 400 is accepted even for an artefact with extinct municipal marks, which
reading A forbids; under B the 750 rule of a) never has any effect. -/
theorem art15_readingB_makes_a_vacuous (ts : List Nat) (b : Bool) :
    art15MarkingAllowedB b ts = art15MarkingAllowedB (!b) ts ∧
    art15MarkingAllowed true [400] = false ∧ art15MarkingAllowedB true [400] = true := by
  refine ⟨rfl, by decide, by decide⟩

/-- Art. 15: under reading A, 750 suffices for both kinds of artefact (the rule for marked ones is stricter). -/
theorem art15_marked_stricter (ts : List Nat) (h : art15MarkingAllowed true ts = true) :
    art15MarkingAllowed false ts = true := by
  unfold art15MarkingAllowed art15MinToque at *
  simp only [List.all_eq_true] at *
  intro t ht
  have := h t ht
  simp at *
  omega

/-- Art. 15-A: the approximate toque bands for gold (790–810) and gold watches (740–760) are disjoint. -/
theorem art15A_gold_bands_disjoint (t : Nat) :
    ¬ (790 ≤ t ∧ t ≤ 810 ∧ 740 ≤ t ∧ t ≤ 760) := by omega

/-- Art. 15-A: no approximate toque exists for palladium, so a used palladium article only has the legal toque. -/
theorem art15A_palladium_only_legal (legal : Nat) (w : Bool) (age : Option Nat) (r : Bool) (t : Nat) :
    art15AToqueAccepted legal .palladium w age r t = decide (legal ≤ t) := by
  simp [art15AToqueAccepted, art15AApproxToque]

/-- Art. 15-A: a 99-year-old gold article of toque 795 is accepted on request even if the legal toque is 800. -/
theorem art15A_old_gold_below_legal :
    art15AToqueAccepted 800 .gold false (some 99) true 795 = true ∧
    art15AToqueAccepted 800 .gold false (some 99) false 795 = false := by decide

/-- Art. 28 n.º 4: the two readings of "interrompendo-se o prazo" give different deadlines.
Submitted on 2 August 2021, with a pause from 6 to 11 August, the suspension ends on 26 August and
the restart on 1 September. -/
theorem art28_suspension_vs_restart_differ :
    art28DesignDeadlineSuspension ⟨2021, 8, 2⟩ [(⟨2021, 8, 6⟩, ⟨2021, 8, 11⟩)] = ⟨2021, 8, 26⟩ ∧
      art28DesignDeadlineRestart ⟨2021, 8, 2⟩ [(⟨2021, 8, 6⟩, ⟨2021, 8, 11⟩)] = ⟨2021, 9, 1⟩ := by
  decide +kernel

/-- Art. 30: a conviction that has been definitively cancelled never disqualifies. -/
theorem art30_cancelled_never_disqualifies (c : Conviction) (h : c.recordDefinitivelyCancelled = true) :
    c.disqualifies = false := by
  simp [Conviction.disqualifies, h]

/-- Art. 30 n.º 3: an operator is unfit whenever one of its managers is. -/
theorem art30_manager_taints_operator (op : Standing) (m : Standing) (ms : List Standing) (on : Date)
    (hm : m ∈ ms) (h : m.personallyUnfit on = true) : operatorUnfit op ms on = true := by
  unfold operatorUnfit
  simp only [Bool.or_eq_true, List.any_eq_true]
  exact Or.inr ⟨m, hm, h⟩

/-- Art. 30 n.º 2 a): a special recovery plan shields only from the insolvency circumstances, not from convictions. -/
theorem art30_plan_does_not_shield_convictions (s : Standing) (on : Date) (c : Conviction)
    (hc : c ∈ s.convictions) (hd : c.disqualifies = true) : s.personallyUnfit on = true := by
  unfold Standing.personallyUnfit
  simp only [Bool.or_eq_true, List.any_eq_true]
  exact Or.inr ⟨c, hc, hd⟩

/-- Art. 34 n.º 3: possession up to 150 days is never an offence. -/
theorem art34_within_150_no_offence (d e a : Nat) (h : d ≤ 150) : art34PossessionOffence d e a = none := by
  unfold art34PossessionOffence art34PossessionLawful
  have h1 : ¬ (420 < d) := by omega
  simp [h1, h]

/-- Art. 34 n.º 6: possession beyond 420 days is always muito grave, whatever the authorisations. -/
theorem art34_beyond_420_muito_grave (d e a : Nat) (h : 420 < d) :
    art34PossessionOffence d e a = some .muitoGrave := by
  unfold art34PossessionOffence
  simp [h]

/-- Art. 34 n.º 3: with three extensions the total can never lawfully exceed 420 days. -/
theorem art34_lawful_implies_le_420 (d e a : Nat) (h : art34PossessionLawful d e a = true) : d ≤ 420 := by
  unfold art34PossessionLawful at h
  simp only [Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq] at h
  omega

/-- Art. 41: the two lists of operators (n.º 1 and n.º 4) are disjoint and cover all operators. -/
theorem art41_regimes_cover (o : Operator) :
    (art41Regime o = .mcpChefeContrastaria) ∨ (art41Regime o = .sir) := by
  cases o <;> simp [art41Regime]

/-- Art. 47 n.º 5: the tolerances nest: within the bar tolerance implies within the other two. -/
theorem art47_tolerances_nest (appraised actual : Int)
    (h : art47WithinTolerance .bar appraised actual = true) :
    art47WithinTolerance .artefactWithoutGems appraised actual = true ∧
    art47WithinTolerance .gemsOrArtefactsSetWithGems appraised actual = true := by
  unfold art47WithinTolerance art47Tolerance at *
  simp only [decide_eq_true_eq] at h ⊢
  by_cases hc : appraised ≥ actual
  · simp only [if_pos hc] at h ⊢
    have h2 : (appraised - actual) * 100000 ≤ 1000 * actual := h
    refine ⟨?_, ?_⟩
    · show (appraised - actual) * 100000 ≤ (10000 : Int) * actual
      omega
    · show (appraised - actual) * 100000 ≤ (20000 : Int) * actual
      omega
  · simp only [if_neg hc] at h ⊢
    have h2 : (actual - appraised) * 100000 ≤ 1000 * actual := h
    refine ⟨?_, ?_⟩
    · show (actual - appraised) * 100000 ≤ (10000 : Int) * actual
      omega
    · show (actual - appraised) * 100000 ≤ (20000 : Int) * actual
      omega

/-- Art. 47 n.º 5: a bar worth 1000 € appraised at 1011 € is outside the 1 % tolerance but an artefact is not. -/
theorem art47_bar_example :
    art47WithinTolerance .bar 101100 100000 = false ∧
    art47WithinTolerance .artefactWithoutGems 101100 100000 = true := by decide

/-- Art. 62 n.º 7: the two readings differ for an artist who sells only own (non-special, non-used) works. -/
theorem art62_exemption_readings_differ :
    art62ExemptFromLoupeAndScale true false false = true ∧
    art62ExemptFromLoupeAndScaleB true false false = false := by decide

/-- Art. 65 n.º 7: pledge lots over six contracts are never allowed. -/
theorem art65_pawn_lot_cap (n : Nat) : art65LotOk (.pawnLot n) = true ↔ n ≤ 6 := by
  simp [art65LotOk]

/-- Art. 65 n.º 2: a sale on day D requires notice by D - 20; notice 19 days before fails, 20 passes. -/
theorem art65_notice_boundary :
    art65NoticeOk ⟨2021, 9, 1⟩ ⟨2021, 9, 21⟩ = true ∧ art65NoticeOk ⟨2021, 9, 2⟩ ⟨2021, 9, 21⟩ = false := by decide

end Law.Acts.Lei_98_2015.P001
