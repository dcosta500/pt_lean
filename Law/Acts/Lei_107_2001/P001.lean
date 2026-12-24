import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Suspensos

/-!
# Lei n.º 107/2001 (Lei do Património Cultural) — procedure, transfers, movable goods, import/export, archives,
# bibliographic and photographic heritage, competence and sanctions — batch 001

Context: `corpo` (the act itself).

## Formalized
* Procedure: 24 (general deadlines and denunciation of delay), 25 (initiative, interested parties, "em vias de
  classificação"), 27 (hearing, public consultation above 10 interested parties).
* Transfers: 36 (communication of transfers), 38 (deeds, registers, annulment).
* Immovables: 42 (suspension on opening of the classification procedure), 54 (works and licences before the plan).
* Movable goods and circulation: 55 (movable cultural goods), 62 (inventory of private goods), 64 (export and
  expedition), 68 (import and admission), 73 (access to documents), 78 (archaeological finds).
* Archives, books, photographs: 83, 85, 86, 87, 90.
* Competence: 94.
* Sanctions: 101, 102, 103 (crimes), 104, 105 (coimas).

## Modelling choices
* Periods in days are day numbers (`Nat`, `Date.toDays`) with the last day included, on
  `calendario`:
  - the administrative procedure (arts. 24 n.º 5, 62 n.º 2 and 94 n.º 3) counts working days (DL
    4/2015 [anexo] art. 87 c), `cpaEnd`). The dilação of art. 88, for a denunciation (art. 24 n.º 5)
    by an interested party who lives outside the mainland, is not modelled;
  - the year of art. 38 n.º 2 to ask for the annulment ends on the corresponding day, and passes
    from a day on which the service is closed to the next working day (art. 87 f)). Art. 23 applies
    the Código do Procedimento Administrativo to the «procedimentos administrativos previstos na
    legislação do património cultural», and the initiative is of the administration. The other
    reading: the annulment is asked in court, outside that procedure, and the year follows the
    Código Civil (DL 47344/1966 [anexo] arts. 279 e) and 296). An end on a Sunday, a holiday or in
    the judicial holidays passes: known on 8 August 2024, the year ends on 1 September 2025, and
    not on 8 August;
  - the year and the 18 months of art. 24 and the communications of arts. 36 n.º 2 and 54 n.º 2
    follow the Código Civil, art. 279: an end on a Sunday or holiday passes to the next working day
    (al. e)), and "15 dias" are two weeks (al. d));
  - art. 25 n.º 5 says "dias úteis" and keeps an arbitrary calendar.
* These ends do not pass to the next working day: the 120 days of art. 42, the 10 years of art. 68
  and the 100 years of art. 73, which are the duration of an effect, and the 30 days of art. 64, a
  minimum notice.
* The 48 hours of art. 78 n.º 1 are consecutive hours: the find may be reported to the police, which
  is always open. The other reading: they are two days, by DL 4/2015 [anexo] art. 87 e), for the
  periods of an administrative procedure, or by DL 47344/1966 [anexo] art. 279 d), «em caso de
  dúvida».
* Judgments that the statute leaves to others ("natureza e extensão das tarefas", "interesse cultural relevante",
  "especial valor", "adequado") are `Bool` inputs. Facts that other articles define (being classified under art. 15, being
  an archive under art. 80) are `Bool` inputs too.
* "Devem ser objecto de classificação / inventário" (arts. 83, 86, 87, 90) is modelled as a predicate "the good
  must be classified (inventoried)", that is, the duty exists; the statute does not say who is liable if it is not met.
* Money of arts. 104 and 105 is in escudos (`500000$00` is `500000`); the conversion to euros is not in the text.
* Penalties of arts. 101 to 103 are frames: a prison term in months or a fine in days, either one, up to the maximum.

## Readings
* Art. 24 n.º 1: the one-year maximum for the inventory applies only if "a natureza e a extensão das tarefas o permitam"
  (`Bool`); otherwise the article sets no maximum for it. N.º 3: the instructor may extend a period fixed for a
  procedure on groups of goods up to the maximum of n.ºs 1, 2 and 4.
* Art. 24 n.º 5: the 60 days to denounce the delay start the day after the maximum period ends, and
  the 60 days of the Administration start the day after the denunciation. Without a valid
  denunciation nothing makes the procedure lapse (`sem_denuncia_sem_caducidade`).
* Art. 24 n.os 2 and 5, immovables: DL 309/2009 [corpo] lets the year be extended once, for the same
  time (art. 19 n.º 1), and the decision come up to 120 days after the denunciation (art. 34 n.º 1).
  Those extensions are not modelled here.
* Art. 25 n.º 5 has two readings (`Leitura25`): the good is "em vias de classificação" from the notification or
  publication of the opening act (`desdeAto`), or only if that act is made within the 60 working days after the request
  (`soSeNoPrazo`).
* Art. 42 n.º 2 does not say when the 120 days start; they are counted from the notification (n.º
  1). They hold only while no other period is fixed. For immovables DL 309/2009 [corpo] art. 15
  fixed it: the suspension lasts until the final decision, unless the opening decision sets another
  period. So `suspensao_120_dias` describes the regime before that act, and `outroPrazo`, a number
  of days, cannot say "until the final decision".
* Art. 42 n.º 4: the caducity is read as applying only to a classification during the suspension.
  The other reading: "suspensos nos termos deste preceito" also covers the licences whose suspension
  has already ended.
* Art. 54 n.º 1 has two readings (`Leitura54`). "Anteriormente à classificação" qualifies both the
  grant of licences and the licensed works (`ambas`), which the comma after "licenciadas" allows; or
  only the works (`soObras`), and the grant of a licence needs the opinion until there is a plan. In
  `ambas` no opinion is needed between the classification and the plan, although the plan is only
  mandatory after the classification.
* Art. 54 n.º 3: only a licence granted after the plan is in force and not in conformity with it, or
  a licence without the prior opinion that n.º 1 asks for, is null; a late communication of the
  licence (n.º 2) is not made a cause of nullity.
* Art. 55: n.º 2 is read as covering goods "não sendo de origem ou de autoria portuguesa", that is, goods that are
  neither by a Portuguese author (or attributed) nor created in national territory.
* Art. 85 n.º 1: "bem como as colecções e espólios literários" is read as qualifying the goods in the hands of public
  bodies (otherwise the proviso "se outro não for o valor invocado" of n.º 2 b) and c) would have no point).
* Art. 85 n.º 3: the four items are examples of species of special value, so a species with one of them can be
  classified even if the special value was not otherwise established.
* Art. 73 n.º 4: after the 100 years the restriction of n.º 3 no longer counts. The limit of n.º 2
  stays: it protects the species, not the information in it.
* Art. 86 b): with an unknown number of copies in public libraries, "não exista mais que um
  exemplar" is not proved, and the duty does not arise from b).
* Art. 87 n.º 1 b) and n.º 2: if the number of copies in public libraries is unknown, b) applies unless the presumption
  of n.º 2 (more than three copies, for works printed in Portugal after 1935 not from clandestine presses) holds. A
  known number overrides the presumption.
* Art. 90 n.º 1: the relative clause "que, sendo notáveis ..., preencham ainda pelo menos um ..." is read as governing
  both the images ("tais espécies") and the collections; the alternative (`soColecoes`) makes the condition apply only
  to collections, series and funds. N.º 1 b): the 25 years of presence in Portugal qualify only the significance for
  foreign photography. Years are counted by calendar year (current year minus year of production).
* Art. 90 n.º 2 adds nothing to n.º 1 as the statute is worded (`n2_implica_n1`).
* Art. 94 n.º 1: the State may classify as of public interest any good; the Autonomous Regions only goods located there.
* Art. 94 n.º 3: an opinion counts if it was given within the 45 days. Without one, the silence
  counts as favourable, and a later opinion does not undo it. If development legislation provides
  otherwise, the article says nothing about the silence (`Parecer.pendente`), and an opinion of any
  date counts.
* Arts. 105 b) and 106 a) (`P002`): both name the breach of arts. 32 and 36 n.os 1 and 2. Art. 106
  a), for the goods classified as of municipal interest, is the special rule, so art. 105 does not
  apply to them.
* Arts. 104, 105: `deslocamentoOuDemolicao` is the breach of arts. 48 and 49 that art. 104 a) names; art. 105 d) says
  "deslocamento ou a demolição ilícita" and is read as the same breach.

## Findings
* Arts. 104 a), b) and 105 d) (`sobreposicao_104_105d`): depends on the reading. For an immovable
  classified as of public interest, the removal or demolition outside arts. 48 and 49, and works
  carried out after an embargo, are in art. 104 a), b) (coima of 500 000$00 to 5 000 000$00 for
  natural persons, 5 000 000$00 to 100 000 000$00 for legal persons) and also in art. 105 d)
  («quando, em qualquer dos casos, a violação respeite a bens classificados como de interesse
  público», 350 000$00 to 3 500 000$00 and 3 500 000$00 to 20 000 000$00).
  - art. 104 a) covers every classified immovable: the same conduct falls under two frames, and if
    the graver one prevails those two limbs of art. 105 d) have no use; only its export limb (art.
    66 n.ºs 1 and 5) and arts. 45 n.º 3 and 51 (already in art. 105 a)) are left;
  - art. 105 d) is the special rule for the goods of public interest, one category of the classified
    ones, and art. 104 a), b) is left for the others. No defect.

## Observations
* `integra55_em_territorio`: every good that conforms to art. 14 n.º 1 and is in national territory is a movable
  cultural good under art. 55, so the 50-year criterion of n.º 1 never decides anything that n.º 1 or n.º 2 does not
  already cover.
* `arquivo_publico_nao_nacional_antigo_duas_classes`: a regional or municipal public archive kept
  permanently and more than 100 years old must be classified as national interest (art. 83 n.º 1 b))
  and as public interest (n.º 2 a)).
* `sobreposicao_86b_87b`: a private bibliographic species with at most one public copy falls under art. 86 b) and art. 87
  n.º 1 b).
* `igreja_nao_municipal`: art. 94 n.º 5 leaves no entity competent to classify church goods as of municipal interest.

## Left out
Nothing of the articles of this batch is triaged. Not encoded: art. 25 n.º 1 (any person may give the impulse; no
restriction to model) and n.º 4 (refers to the law); art. 36 only as far as duties and deadline; art. 64 n.º 3 as a
provisional measure of the administration (`vedacaoNaoObrigaAquisicao`); art. 68 n.º 3 (the law will regulate);
art. 73 n.º 1 (the law promotes access); art. 78 n.º 1 duties of the police (custody and information);
the sanctions of other acts and the effect of attempt, negligence and accessory sanctions on the coimas.
-/

namespace Law.Acts.Lei_107_2001.P001

open Law Law.Prazos

/-- Degree of classification of a cultural good (art. 15 and art. 94 n.º 1). -/
inductive Grau | nacional | publico | municipal
  deriving DecidableEq, Repr

/-! ## Art. 24 — general deadlines -/

/-- The procedures whose duration art. 24 limits. -/
inductive Procedimento24 | inventariacao | classificacao | zonaEspecialProtecao
  deriving DecidableEq, Repr

/-- Source: Lei 107/2001 [corpo] art. 24 n.ºs 1, 2 and 4 (vigor 1900-01-01). Maximum duration in months: inventory 12 (only if the nature and extent of the tasks allow it), classification 12, special protection zone 18. -/
def prazoMaximoMeses24 (p : Procedimento24) (naturezaPermite : Bool) : Option Nat :=
  match p with
  | .inventariacao => if naturezaPermite then some 12 else none
  | .classificacao => some 12
  | .zonaEspecialProtecao => some 18

/-- Source: Lei 107/2001 [corpo] art. 24 n.ºs 1, 2 and 4 (vigor 1900-01-01). Last day of the maximum
period, counted in months from the start of the procedure, or the next working day; `none` if the
article sets no maximum. -/
def fimPrazo24 (inicio : Date) (p : Procedimento24) (naturezaPermite : Bool) : Option Date :=
  (prazoMaximoMeses24 p naturezaPermite).map fun meses => passaFim (addMonths inicio meses)

/-- Classification opened on 9 February 2024: the year ends on Sunday, 9 February 2025. -/
example : fimPrazo24 ⟨2024, 2, 9⟩ .classificacao true = some ⟨2025, 2, 10⟩ := by decide +kernel

/-- Source: Lei 107/2001 [corpo] art. 24 n.º 3 (vigor 1900-01-01). For procedures on groups of goods (conjuntos, sítios, colecções, fundos or equivalent) the instructor may extend the period fixed (`fixado`, in months) to `novo`, but not beyond the maximum of the procedure. -/
def prorrogacaoAdmissivel24 (p : Procedimento24) (naturezaPermite conjunto : Bool) (fixado novo : Nat) : Bool :=
  conjunto && decide (fixado ≤ novo) &&
    (match prazoMaximoMeses24 p naturezaPermite with
     | some m => decide (novo ≤ m)
     | none => true)

/-- Source: Lei 107/2001 [corpo] art. 24 n.º 5 (vigor 1900-01-01); DL 4/2015 [anexo] art. 87 c)
(vigor 1900-01-01). The last of the 60 working days, either to denounce the delay (from the end of
the maximum period) or to decide (from the denunciation). -/
def fimSessentaDias24 (inicio : Nat) : Nat := cpaEnd calendario false inicio 60

/-- Source: Lei 107/2001 [corpo] art. 24 n.º 5 (vigor 1900-01-01). The denunciation of the delay is
valid if made by an interested person within the 60 days after the maximum period ended on day
`fim`. -/
def denunciaValida24 (fim denuncia : Nat) : Bool :=
  decide (fim < denuncia) && decide (denuncia ≤ fimSessentaDias24 fim)

/-- Source: Lei 107/2001 [corpo] art. 24 n.º 5 (vigor 1900-01-01). After a valid denunciation the
Administration must decide expressly within the same time (`decisao` is the day of the express
decision, if any). -/
def decidiuAtempo24 (denuncia : Nat) (decisao : Option Nat) : Bool :=
  match decisao with
  | some d => decide (d ≤ fimSessentaDias24 denuncia)
  | none => false

/-- Source: Lei 107/2001 [corpo] art. 24 n.º 5 (vigor 1900-01-01). The procedure lapses (caducidade)
on day `hoje` if the delay was validly denounced, the 60 days of the Administration have passed and
no express decision was made in them. -/
def caducidade24 (fim denuncia hoje : Nat) (decisao : Option Nat) : Bool :=
  denunciaValida24 fim denuncia && decide (fimSessentaDias24 denuncia < hoje) &&
    !decidiuAtempo24 denuncia decisao

/-- Delay denounced on 6 January 2025: the Administration may decide until 31 March. -/
example :
    let caduca := fun hoje : Date =>
      caducidade24 (Date.toDays ⟨2024, 12, 31⟩) (Date.toDays ⟨2025, 1, 6⟩) hoje.toDays none
    caduca ⟨2025, 3, 31⟩ = false ∧ caduca ⟨2025, 4, 1⟩ = true := by decide +kernel

theorem sem_denuncia_sem_caducidade (fim denuncia hoje : Nat) (decisao : Option Nat)
    (h : denunciaValida24 fim denuncia = false) : caducidade24 fim denuncia hoje decisao = false := by
  simp [caducidade24, h]

theorem decisao_atempo_evita_caducidade (fim denuncia hoje d : Nat)
    (h : d ≤ fimSessentaDias24 denuncia) :
    caducidade24 fim denuncia hoje (some d) = false := by
  simp [caducidade24, decidiuAtempo24, h]

theorem caducidade_estavel (fim denuncia h1 h2 : Nat) (decisao : Option Nat) (h : h1 ≤ h2)
    (hc : caducidade24 fim denuncia h1 decisao = true) : caducidade24 fim denuncia h2 decisao = true := by
  unfold caducidade24 at hc ⊢
  simp only [Bool.and_eq_true, decide_eq_true_eq] at hc ⊢
  exact ⟨⟨hc.1.1, by omega⟩, hc.2⟩

theorem prorrogacao_respeita_maximo (p : Procedimento24) (np cj : Bool) (f n m : Nat)
    (hm : prazoMaximoMeses24 p np = some m) (h : prorrogacaoAdmissivel24 p np cj f n = true) : n ≤ m := by
  simp [prorrogacaoAdmissivel24, hm] at h
  omega

/-! ## Art. 25 — start of the procedure -/

/-- Who takes the initiative of a classification or inventory procedure. -/
inductive Origem25 | estado | regiaoAutonoma | autarquiaLocal | pessoaSingularOuColectiva
  deriving DecidableEq, Repr

/-- Source: Lei 107/2001 [corpo] art. 25 n.º 2 (vigor 1900-01-01). The State, the Autonomous Regions and the local authorities may take the initiative; a natural or legal person only if it has standing ("legitimidade, nos termos gerais"). -/
def podeTerIniciativa25 (o : Origem25) (legitimidade : Bool) : Bool :=
  match o with
  | .pessoaSingularOuColectiva => legitimidade
  | _ => true

/-- Source: Lei 107/2001 [corpo] art. 25 n.º 3 (vigor 1900-01-01). For the notification of the act that opens the procedure the municipality of the area where the good is situated is also an interested party. -/
def interessadoParaNotificacao25 (interessadoGeral municipioDaAreaDoBem : Bool) : Bool :=
  interessadoGeral || municipioDaAreaDoBem

/-- Source: Lei 107/2001 [corpo] art. 25 n.º 5 (vigor 1900-01-01). Last day of the 60 working days (dias úteis) after the request came in on day `entrada`, for a calendar `C`. -/
def prazoAbertura25 (C : Cal) (entrada : Nat) : Nat := addC C.biz entrada 60

/-- The two readings of art. 25 n.º 5. -/
inductive Leitura25
  /-- the good is in the course of classification from the notification or publication of the opening act -/
  | desdeAto
  /-- ... and only if that act is made within the 60 working days after the request -/
  | soSeNoPrazo
  deriving DecidableEq, Repr

/-- Source: Lei 107/2001 [corpo] art. 25 n.º 5 (vigor 1900-01-01). A good is "em vias de classificação" on day `hoje` from the day of the notification or publication (`ato`) of the act that opens the procedure; under `soSeNoPrazo` only if the act came within 60 working days of the request. -/
def emViasClassificacao25 (l : Leitura25) (C : Cal) (entrada : Nat) (ato : Option Nat) (hoje : Nat) : Bool :=
  match ato with
  | none => false
  | some a =>
    decide (a ≤ hoje) &&
      (match l with
       | .desdeAto => true
       | .soSeNoPrazo => decide (a ≤ prazoAbertura25 C entrada))

theorem soSeNoPrazo_implica_desdeAto (C : Cal) (e : Nat) (a : Option Nat) (h : Nat)
    (hh : emViasClassificacao25 .soSeNoPrazo C e a h = true) : emViasClassificacao25 .desdeAto C e a h = true := by
  cases a with
  | none => simp [emViasClassificacao25] at hh
  | some a => simp [emViasClassificacao25] at hh ⊢; exact hh.1

/-- The act comes after the 60 working days: the two readings differ (the later act is still the start under `desdeAto`). -/
theorem leituras25_divergem (C : Cal) (e : Nat) :
    emViasClassificacao25 .desdeAto C e (some (prazoAbertura25 C e + 1)) (prazoAbertura25 C e + 1) = true ∧
    emViasClassificacao25 .soSeNoPrazo C e (some (prazoAbertura25 C e + 1)) (prazoAbertura25 C e + 1) = false := by
  simp [emViasClassificacao25]

/-! ## Art. 27 — hearing -/

/-- Source: Lei 107/2001 [corpo] art. 27 n.º 1 (vigor 1900-01-01). The final decision may be taken only after the interested parties were heard (in the terms of the CPA). -/
def podeDecidir27 (interessadosOuvidos : Bool) : Bool := interessadosOuvidos

/-- Source: Lei 107/2001 [corpo] art. 27 n.º 2 (vigor 1900-01-01). Public consultation is held when there are more than 10 interested parties. -/
def consultaPublica27 (nInteressados : Nat) : Bool := decide (10 < nInteressados)

/-! ## Art. 36 — communication of transfers; art. 38 — deeds and registers -/

/-- Acts of disposal that art. 36 looks at. -/
inductive Ato36 | alienacao | constituicaoDireitoRealGozo | dacaoEmPagamento | heranca | legado
  deriving DecidableEq, Repr

/-- The inter vivos acts of art. 36 n.º 1. -/
def Ato36.interVivos : Ato36 → Bool
  | .alienacao | .constituicaoDireitoRealGozo | .dacaoEmPagamento => true
  | _ => false

/-- The situation of a good for art. 36. -/
structure Bem36 where
  /-- classified under art. 15 -/
  classificado15 : Bool
  emViasClassificacao : Bool
  /-- situated in the protection zone of a good classified under art. 15 or in course of classification -/
  naZonaProtecaoDeBemProtegido : Bool

/-- Source: Lei 107/2001 [corpo] art. 36 n.º 1 (vigor 1900-01-01). Alienation, creation of another right in rem of enjoyment, or giving in payment of a classified good (art. 15) or one in course of classification depends on prior written communication to the service in charge. -/
def exigeComunicacaoPrevia36 (b : Bem36) (a : Ato36) : Bool :=
  a.interVivos && (b.classificado15 || b.emViasClassificacao)

/-- Source: Lei 107/2001 [corpo] art. 36 n.ºs 2 and 3 (vigor 1900-01-01). Transmission by inheritance or legacy must be communicated by the head of the estate (cabeça-de-casal), for a classified good, one in course of classification, or one in the protection zone of either. -/
def exigeComunicacaoSucessoria36 (b : Bem36) (a : Ato36) : Bool :=
  (decide (a = .heranca) || decide (a = .legado)) &&
    (b.classificado15 || b.emViasClassificacao || b.naZonaProtecaoDeBemProtegido)

/-- Source: Lei 107/2001 [corpo] art. 36 n.º 2 (vigor 1900-01-01). Last day of the three months
after the opening of the succession, or the next working day. -/
def fimPrazoSucessao36 (abertura : Date) : Date := passaFim (addMonths abertura 3)

/-- Source: Lei 107/2001 [corpo] art. 36 n.º 2 (vigor 1900-01-01). The communication is on time if made within the three months from the opening of the succession. -/
def comunicacaoSucessoriaAtempo36 (abertura comunicacao : Date) : Bool :=
  decide (comunicacao ≤ fimPrazoSucessao36 abertura)

/-- Succession opened on 8 March 2025: the three months end on Sunday, 8 June, and pass to
Monday. -/
example : comunicacaoSucessoriaAtempo36 ⟨2025, 3, 8⟩ ⟨2025, 6, 9⟩ = true ∧
    comunicacaoSucessoriaAtempo36 ⟨2025, 3, 8⟩ ⟨2025, 6, 10⟩ = false := by decide +kernel

/-- A good in a protection zone, not itself classified, needs communication of a succession but not prior communication of a sale. -/
theorem zona_protecao_so_sucessao :
    ∃ b a a', exigeComunicacaoPrevia36 b a = false ∧ exigeComunicacaoSucessoria36 b a' = true :=
  ⟨⟨false, false, true⟩, .alienacao, .heranca, by decide, by decide⟩

theorem sucessao_nunca_previa (b : Bem36) (a : Ato36) (h : exigeComunicacaoSucessoria36 b a = true) :
    exigeComunicacaoPrevia36 b a = false := by
  cases a <;> simp_all [exigeComunicacaoSucessoria36, exigeComunicacaoPrevia36, Ato36.interVivos]

/-- Source: Lei 107/2001 [corpo] art. 38 n.º 1 (vigor 1900-01-01). Failure to make a communication that the previous articles require prevents the notary from drawing up the deed and the registrar from registering the act. -/
def impedeEscrituraERegisto38 (comunicacaoExigida comunicacaoFeita : Bool) : Bool :=
  comunicacaoExigida && !comunicacaoFeita

/-- Source: Lei 107/2001 [corpo] art. 38 n.º 2 (vigor 1900-01-01). Last day to have the act
annulled: one year from the day the competent member of the central, regional or municipal
administration learns of it, or the first day after that on which the service is open. -/
def fimPrazoAnulacao38 (conhecimento : Date) : Date :=
  Date.ofDays (roll calendario.opn (addMonths conhecimento 12).toDays)

/-- Known on 9 August 2024: the year ends on Saturday, 9 August 2025, and passes to Monday. -/
example : fimPrazoAnulacao38 ⟨2024, 8, 9⟩ = ⟨2025, 8, 11⟩ := by decide +kernel

/-- Source: Lei 107/2001 [corpo] art. 38 n.º 2 (vigor 1900-01-01). An alienation, creation of another right in rem of enjoyment or giving in payment made against art. 35 or art. 36 n.º 1 may be annulled by the courts, on the initiative of the competent member of the administration, within one year of knowing it. -/
def podeAnular38 (ato : Ato36) (violouArt35 violouArt36n1 iniciativaDoMembroCompetente : Bool)
    (conhecimento hoje : Date) : Bool :=
  ato.interVivos && (violouArt35 || violouArt36n1) && iniciativaDoMembroCompetente &&
    decide (hoje ≤ fimPrazoAnulacao38 conhecimento)

theorem sucessao_nao_anulavel (v35 v36 i : Bool) (c h : Date) (a : Ato36) (ha : a.interVivos = false) :
    podeAnular38 a v35 v36 i c h = false := by
  simp [podeAnular38, ha]

/-! ## Art. 42 — effects of the opening of the procedure -/

/-- Source: Lei 107/2001 [corpo] art. 42 n.ºs 1 and 2 (vigor 1900-01-01). Length in days of the suspension of licensing procedures and of the effects of licences: the period fixed by development legislation (`outroPrazo`) or, if none, 120 days. -/
def prazoSuspensao42 (outroPrazo : Option Nat) : Nat := outroPrazo.getD 120

/-- Source: Lei 107/2001 [corpo] art. 42 n.ºs 1 and 2 (vigor 1900-01-01). The notification (day `notif`) of the opening of the classification of an immovable under art. 15 suspends urbanistic licensing procedures and the effects of licences already granted, until the end of the period. -/
def suspensaoEmVigor42 (imovel15 : Bool) (notif : Nat) (outroPrazo : Option Nat) (dia : Nat) : Bool :=
  imovel15 && decide (notif ≤ dia) && decide (dia ≤ notif + prazoSuspensao42 outroPrazo)

/-- Source: Lei 107/2001 [corpo] art. 42 n.º 3 (vigor 1900-01-01). An urbanistic operation carried out on day `dia`, while the suspension is in force, is illegal. -/
def operacaoIlegal42 (imovel15 : Bool) (notif : Nat) (outroPrazo : Option Nat) (dia : Nat) : Bool :=
  suspensaoEmVigor42 imovel15 notif outroPrazo dia

/-- Source: Lei 107/2001 [corpo] art. 42 n.º 3 (vigor 1900-01-01). For an illegal operation the competent heritage administration or the municipalities may order reconstruction or demolition, by the offender or at his cost. -/
def podeOrdenarReposicao42 (operacaoIlegal : Bool) : Bool := operacaoIlegal

/-- Source: Lei 107/2001 [corpo] art. 42 n.º 4 (vigor 1900-01-01). Classification (on day `classificacao`) of an immovable whose procedures, licences and authorisations were suspended makes them lapse, if it comes while the suspension is in force. -/
def caducaramLicencas42 (imovel15 : Bool) (notif : Nat) (outroPrazo : Option Nat) (classificacao : Option Nat) (hoje : Nat) : Bool :=
  match classificacao with
  | none => false
  | some c => suspensaoEmVigor42 imovel15 notif outroPrazo c && decide (c ≤ hoje)

/-- Source: Lei 107/2001 [corpo] art. 42 n.º 4 (vigor 1900-01-01). The holder of a right extinguished by the caducity has a right to fair compensation for the abnormal and special charges and losses. -/
def temDireitoIndemnizacao42 (caducou encargosAnormaisEspeciais : Bool) : Bool := caducou && encargosAnormaisEspeciais

theorem suspensao_120_dias (notif dia : Nat) :
    suspensaoEmVigor42 true notif none dia = true ↔ notif ≤ dia ∧ dia ≤ notif + 120 := by
  simp [suspensaoEmVigor42, prazoSuspensao42]

theorem classificacao_tardia_nao_caduca (notif c hoje : Nat) (h : notif + 120 < c) :
    caducaramLicencas42 true notif none (some c) hoje = false := by
  simp [caducaramLicencas42, suspensaoEmVigor42, prazoSuspensao42]
  omega

/-! ## Art. 54 — works and licences before the plan -/

/-- What art. 54 n.º 1 submits to a prior opinion. -/
inductive AtoSujeitoAParecer54 | concessaoDeLicenca | realizacaoDeObrasLicenciadas
  deriving DecidableEq, Repr

/-- The two readings of "anteriormente à classificação" in art. 54 n.º 1. -/
inductive Leitura54
  /-- it qualifies the grant of licences and the licensed works -/
  | ambas
  /-- it qualifies only the licensed works -/
  | soObras
  deriving DecidableEq, Repr

/-- Source: Lei 107/2001 [corpo] art. 54 n.º 1 (vigor 1900-01-01). Until a plan of art. 53 is made,
granting licences, or carrying out licensed works, for a monument, group or site, before the
classification, requires the prior favourable opinion of the competent heritage administration. -/
def exigeParecerPrevio54 (l : Leitura54) (ato : AtoSujeitoAParecer54)
    (planoElaborado anteriorAClassificacao : Bool) : Bool :=
  !planoElaborado &&
    (anteriorAClassificacao || (decide (l = .soObras) && decide (ato = .concessaoDeLicenca)))

/-- The readings differ only in a licence granted after the classification and before the plan. -/
theorem leituras54_divergem_iff (a : AtoSujeitoAParecer54) (pl ant : Bool) :
    exigeParecerPrevio54 .ambas a pl ant ≠ exigeParecerPrevio54 .soObras a pl ant ↔
      a = .concessaoDeLicenca ∧ pl = false ∧ ant = false := by
  cases a <;> cases pl <;> cases ant <;> decide

/-- Source: Lei 107/2001 [corpo] art. 54 n.º 2 (vigor 1900-01-01). Once the detailed safeguard plan is in force the municipalities may license works in conformity with it. -/
def municipioPodeLicenciar54 (planoEmVigor conformeAoPlano : Bool) : Bool := planoEmVigor && conformeAoPlano

/-- Source: Lei 107/2001 [corpo] art. 54 n.º 2 (vigor 1900-01-01). The licences granted must be
communicated to the heritage administration within 15 days of the licence. -/
def comunicacaoLicencaAtempo54 (licenca comunicacao : Nat) : Bool :=
  decide (comunicacao ≤ ccEnd calendario licenca 15)

/-- Licence of Sunday, 9 February 2025: the two weeks end on Sunday, the 23rd, and pass to
Monday. -/
example :
    let atempo := fun d : Date =>
      comunicacaoLicencaAtempo54 (Date.toDays ⟨2025, 2, 9⟩) d.toDays
    atempo ⟨2025, 2, 24⟩ = true ∧ atempo ⟨2025, 2, 25⟩ = false := by decide +kernel

/-- Source: Lei 107/2001 [corpo] art. 54 n.º 3 (vigor 1900-01-01). A licensing act is null if it
needed the prior opinion of n.º 1 and had no favourable one, or if it was granted after the plan
came into force and is not in conformity with it. -/
def actoNulo54 (l : Leitura54) (planoElaborado anteriorAClassificacao parecerFavoravel planoEmVigor
    conformeAoPlano : Bool) : Bool :=
  (exigeParecerPrevio54 l .concessaoDeLicenca planoElaborado anteriorAClassificacao &&
      !parecerFavoravel) ||
    (planoEmVigor && !conformeAoPlano)

/-- With the plan in force and the act not in conformity, it is null whatever the opinion. -/
theorem fora_do_plano_nulo (l : Leitura54) (pl a p : Bool) :
    actoNulo54 l pl a p true false = true := by
  simp [actoNulo54]

/-- A licence granted after the classification, with no plan and no opinion: valid or null,
depending on the reading. -/
theorem licenca_apos_classificacao_sem_parecer :
    actoNulo54 .ambas false false false false false = false ∧
      actoNulo54 .soObras false false false false false = true := by decide

/-! ## Art. 55 — movable cultural goods -/

/-- A movable good, with the facts art. 55 looks at. -/
structure BemMovel where
  /-- conforms to art. 14 n.º 1 -/
  conforme14n1 : Bool
  autorPortuguesOuAtribuido : Bool
  criadoEmTerritorioNacional : Bool
  desmembramentoDeImovelNacional : Bool
  encomendadoOuDistribuidoPorEntidadeNacional : Bool
  foiPropriedadeDeEntidadeNacional : Bool
  /-- represents or witnesses relevant national experiences or facts, with natural elements of Portuguese cultural reality added -/
  testemunhaVivenciaNacionalComElementosNaturais : Bool
  emTerritorioNacional : Bool
  anosEmTerritorioPortugues : Nat
  especialInteresseEstudoCivilizacaoPortuguesa : Bool

/-- Source: Lei 107/2001 [corpo] art. 55 n.º 1 (vigor 1900-01-01). A good conforming to art. 14 n.º 1 is a movable cultural good if it is by a Portuguese author (or attributed), made in national territory, from the dismemberment of immovables there, commissioned, distributed or owned by national entities, witness of national experiences, in Portugal for more than 50 years, or of special interest for the study of Portuguese civilisation. -/
def integraN1_55 (b : BemMovel) : Bool :=
  b.conforme14n1 &&
    (b.autorPortuguesOuAtribuido || b.criadoEmTerritorioNacional || b.desmembramentoDeImovelNacional ||
      b.encomendadoOuDistribuidoPorEntidadeNacional || b.foiPropriedadeDeEntidadeNacional ||
      b.testemunhaVivenciaNacionalComElementosNaturais || decide (50 < b.anosEmTerritorioPortugues) ||
      b.especialInteresseEstudoCivilizacaoPortuguesa)

/-- Source: Lei 107/2001 [corpo] art. 55 n.º 2 (vigor 1900-01-01). Goods that are not of Portuguese origin or authorship are also movable cultural goods if they are in national territory and conform to art. 14 n.º 1. -/
def integraN2_55 (b : BemMovel) : Bool :=
  b.conforme14n1 && b.emTerritorioNacional && !(b.autorPortuguesOuAtribuido || b.criadoEmTerritorioNacional)

/-- Source: Lei 107/2001 [corpo] art. 55 n.ºs 1 and 2 (vigor 1900-01-01). Movable cultural good: n.º 1 or n.º 2. -/
def integra55 (b : BemMovel) : Bool := integraN1_55 b || integraN2_55 b

/-- Species of movable cultural goods of art. 55 n.º 3. -/
inductive Especie55
  | artistica | etnografica | cientifica | tecnica | arqueologica | arquivistica | audiovisual | bibliografica
  | fotografica | fonografica
  /-- any other that the development legislation considers -/
  | outra
  deriving DecidableEq, Repr

/-- Source: Lei 107/2001 [corpo] art. 55 n.º 3 (vigor 1900-01-01). The goods of n.º 2 are artistic, ethnographic, scientific, technical, archaeological, archival, audiovisual, bibliographic, photographic and phonographic species, and any other that development legislation considers (`consideradaPorLei`). -/
def especieAdmitida55 (e : Especie55) (consideradaPorLei : Bool) : Bool :=
  match e with
  | .outra => consideradaPorLei
  | _ => true

/-- A good conforming to art. 14 n.º 1 and in national territory is always a movable cultural good: the 50-year criterion decides nothing that the origin and territory criteria do not. -/
theorem integra55_em_territorio (b : BemMovel) (h1 : b.conforme14n1 = true) (h2 : b.emTerritorioNacional = true) :
    integra55 b = true := by
  simp [integra55, integraN1_55, integraN2_55, h1, h2]
  by_cases a : b.autorPortuguesOuAtribuido = true <;> by_cases c : b.criadoEmTerritorioNacional = true <;> simp [a, c]

/-! ## Art. 62 — inventory of goods of private persons -/

/-- Source: Lei 107/2001 [corpo] art. 62 n.º 1 (vigor 1900-01-01). Any person may ask, with grounds and with all relevant elements, for the inventory of a good, collection or group that it holds. -/
def pedidoInventariacaoValido62 (fundamentado detentor juntouElementos : Bool) : Bool :=
  fundamentado && detentor && juntouElementos

/-- Source: Lei 107/2001 [corpo] art. 62 n.º 2 (vigor 1900-01-01). The request must be decided
within 90 days, which are working days. -/
def decididoAtempo62 (pedido decisao : Nat) : Bool :=
  decide (decisao ≤ cpaEnd calendario false pedido 90)

/-- Request of 6 January 2025. -/
example :
    let atempo := fun d : Date => decididoAtempo62 (Date.toDays ⟨2025, 1, 6⟩) d.toDays
    atempo ⟨2025, 5, 15⟩ = true ∧ atempo ⟨2025, 5, 16⟩ = false := by decide +kernel

/-- Source: Lei 107/2001 [corpo] art. 62 n.º 3 (vigor 1900-01-01). Inclusion in the general inventory gives the holder the right to an identity title. -/
def temDireitoTitulo62 (incluidoNoInventarioGeral detentor : Bool) : Bool := incluidoNoInventarioGeral && detentor

/-! ## Art. 64 — export and expedition; art. 68 — import and admission -/

/-- Source: Lei 107/2001 [corpo] art. 64 n.ºs 1 and 2 (vigor 1900-01-01). Export or expedition (temporary or definitive) is subject to prior communication if the good is part of cultural heritage, registered or not, and in particular if it is a species of art. 55 n.º 3, whatever the final assessment of its cultural interest. -/
def sujeitoComunicacao64 (integraPatrimonio especieDo55n3 : Bool) : Bool := integraPatrimonio || especieDo55n3

/-- Source: Lei 107/2001 [corpo] art. 64 n.º 1 (vigor 1900-01-01). The communication must be made at least 30 days before the day of the export or expedition. -/
def comunicacaoAtempo64 (comunicacao saida : Nat) : Bool := decide (comunicacao + 30 ≤ saida)

/-- Source: Lei 107/2001 [corpo] art. 64 n.º 3 (vigor 1900-01-01). The heritage administration may bar the export or expedition at once, as a provisional measure, without the State becoming bound to acquire the thing. -/
def vedacaoNaoObrigaAquisicao (_vedouLiminarmente : Bool) : Bool := false

/-- Source: Lei 107/2001 [corpo] art. 64 n.º 4 (vigor 1900-01-01). An export or expedition is illicit if it does not obey art. 64 n.º 1, art. 65, art. 66 n.ºs 1 and 5 or art. 67; each flag says that the rule was obeyed (or does not apply). -/
def exportacaoIlicita64 (cumpre64n1 cumpre65 cumpre66n1 cumpre66n5 cumpre67 : Bool) : Bool :=
  !(cumpre64n1 && cumpre65 && cumpre66n1 && cumpre66n5 && cumpre67)

/-- Source: Lei 107/2001 [corpo] art. 68 n.º 1 (vigor 1900-01-01). Import and admission of cultural goods are subject to art. 64 n.ºs 1 and 2: prior communication, 30 days in advance. -/
def comunicacaoImportacaoAtempo68 (integraPatrimonio especieDo55n3 : Bool) (comunicacao entrada : Nat) : Bool :=
  !sujeitoComunicacao64 integraPatrimonio especieDo55n3 || comunicacaoAtempo64 comunicacao entrada

/-- Source: Lei 107/2001 [corpo] art. 68 n.º 2 (vigor 1900-01-01). For an import or admission by a private person made in accordance with the law, the good may not be classified as of national or public interest in the 10 years after it, unless the owner agrees. -/
def classificacaoVedada68 (importacaoLicitaPorParticular proprietarioAcorda : Bool) (g : Grau) (importacao classificacao : Date) : Bool :=
  importacaoLicitaPorParticular && !proprietarioAcorda && (decide (g = .nacional) || decide (g = .publico)) &&
    decide (importacao ≤ classificacao) && decide (classificacao ≤ addMonths importacao 120)

/-- Source: Lei 107/2001 [corpo] art. 68 n.º 2 (vigor 1900-01-01). The owner has the right to an identification title, equivalent to the status of inventoried good. -/
def temDireitoTituloIdentificacao68 (importacaoLicitaPorParticular : Bool) : Bool := importacaoLicitaPorParticular

theorem classificacao_municipal_nunca_vedada (a b : Bool) (i c : Date) :
    classificacaoVedada68 a b .municipal i c = false := by
  simp [classificacaoVedada68]

theorem classificacao_vedada_dez_anos (i c : Date) (hc : addMonths i 120 < c) :
    classificacaoVedada68 true false .nacional i c = false := by
  have : ¬ (c ≤ addMonths i 120) := fun h => absurd hc (Nat.not_lt.mpr h)
  simp [classificacaoVedada68, this]

/-! ## Art. 73 — access to documents -/

/-- How a document may be accessed under art. 73. -/
inductive Acesso73 | original | copiaExpurgada | negado
  deriving DecidableEq, Repr

/-- Source: Lei 107/2001 [corpo] art. 73 n.º 4 (vigor 1900-01-01). Legal restrictions on the communicability of heritage documents lapse after 100 years from the date of production, or earlier if the law sets a shorter period (`prazoEspecialAnos`). -/
def restricaoCaducou73 (producao hoje : Date) (prazoEspecialAnos : Option Nat) : Bool :=
  let anos := match prazoEspecialAnos with
    | some k => min k 100
    | none => 100
  decide (addMonths producao (12 * anos) < hoje)

theorem restricao_caduca_depois_de_cem_anos (p h : Date) (hh : addMonths p 1200 < h) :
    restricaoCaducou73 p h (some 100) = true ∧ restricaoCaducou73 p h none = true := by
  simp [restricaoCaducou73, hh]

/-- Source: Lei 107/2001 [corpo] art. 73 n.ºs 2, 3 and 4 (vigor 1900-01-01). Access is limited by
the needs of conservation. A document with elements harmful to fundamental rights and values is not
accessible unless an expurgated copy can be shown, which is then the access given; that restriction
ends when it lapses (`restricaoCaducou73`). -/
def acesso73 (conservacaoImpede contemElementosLesivos copiaExpurgadaPossivel
    restricaoCaducada : Bool) : Acesso73 :=
  if conservacaoImpede then .negado
  else if contemElementosLesivos && !restricaoCaducada then
    (if copiaExpurgadaPossivel then .copiaExpurgada else .negado)
  else .original

/-- A document of 1850 with harmful elements and no expurgated copy is open; one of 1950 is not. -/
example :
    let acesso := fun producao : Date =>
      acesso73 false true false (restricaoCaducou73 producao ⟨2025, 1, 6⟩ none)
    acesso ⟨1850, 5, 1⟩ = .original ∧ acesso ⟨1950, 5, 1⟩ = .negado := by decide +kernel

/-- Conservation still bars the access after the 100 years. -/
theorem conservacao_impede_sempre (lesivos copia caducada : Bool) :
    acesso73 true lesivos copia caducada = .negado := by
  simp [acesso73]

/-! ## Art. 78 — archaeological finds -/

/-- Source: Lei 107/2001 [corpo] art. 78 n.º 1 (vigor 1900-01-01). The finder of archaeological evidence, on public or private land or under water, must report it within 48 hours of the find (hours are counted as absolute hour numbers) to the heritage administration or the police. -/
def comunicadoAtempo78 (achado comunicacao : Nat) : Bool := decide (comunicacao ≤ achado + 48)

/-- Source: Lei 107/2001 [corpo] art. 78 n.º 2 (vigor 1900-01-01). The fortuitous discovery of movable archaeological goods with commercial value gives the finder a right to a reward in the terms of the law. -/
def temDireitoRecompensa78 (fortuita movel arqueologico valorComercial : Bool) : Bool :=
  fortuita && movel && arqueologico && valorComercial

/-! ## Art. 83 — archives -/

/-- Nature of an archive or artificial collection. -/
inductive Natureza83 | publicoNacional | publicoRegional | publicoMunicipal | privado | colecaoFactica
  deriving DecidableEq, Repr

/-- Public archives. -/
def Natureza83.publico : Natureza83 → Bool
  | .publicoNacional | .publicoRegional | .publicoMunicipal => true
  | _ => false

/-- An archive or artificial collection (art. 80), with the facts art. 83 looks at. -/
structure Arquivo83 where
  natureza : Natureza83
  /-- kept permanently after an evaluation concluded in the terms of the law -/
  conservadoPermanenteAposAvaliacao : Bool
  /-- kept permanently (private archives of art. 83 n.º 2 b)) -/
  conservadoPermanente : Bool
  anos : Nat
  /-- of priceless cultural interest, having regard to art. 82 -/
  interesseInestimavel82 : Bool
  caracteristica82b : Bool
  caracteristica82c : Bool
  caracteristica82d : Bool
  /-- private archive produced by a private legal person integrated in the public sector -/
  produzidoPorPessoaPrivadaDoSectorPublico : Bool
  naPosseDoEstado : Bool
  /-- of relevant cultural interest, having regard to art. 82 -/
  interesseRelevante82 : Bool
  proprietarioConsente : Bool
  /-- covered by art. 80 -/
  abrangidoArt80 : Bool
  /-- in the hands or the custody of the State -/
  posseOuGuardaDoEstado : Bool
  apresentadoVoluntariamente : Bool
  /-- another reason for the inventory under the general regime was invoked -/
  outroMotivoInventariacao : Bool

/-- Source: Lei 107/2001 [corpo] art. 83 n.º 1 (vigor 1900-01-01). Must be classified as of national interest: a) national public archives kept permanently after evaluation; b) public archives more than 100 years old; c) private archives and artificial collections of priceless cultural interest (art. 82). -/
def deveClassificarNacional83 (a : Arquivo83) : Bool :=
  (decide (a.natureza = .publicoNacional) && a.conservadoPermanenteAposAvaliacao) ||
  (a.natureza.publico && decide (100 < a.anos)) ||
  (!a.natureza.publico && a.interesseInestimavel82)

/-- Source: Lei 107/2001 [corpo] art. 83 n.º 2 (vigor 1900-01-01). Must be classified as of public interest: a) regional or municipal public archives kept permanently after evaluation; b) private archives of private legal persons integrated in the public sector, kept permanently; c) private archives and artificial collections with any characteristic of art. 82 b), c) or d) held by the State; d) other private ones of relevant cultural interest whose owners consent. -/
def deveClassificarPublico83 (a : Arquivo83) : Bool :=
  ((decide (a.natureza = .publicoRegional) || decide (a.natureza = .publicoMunicipal)) &&
      a.conservadoPermanenteAposAvaliacao) ||
  (decide (a.natureza = .privado) && a.produzidoPorPessoaPrivadaDoSectorPublico && a.conservadoPermanente) ||
  (!a.natureza.publico && (a.caracteristica82b || a.caracteristica82c || a.caracteristica82d) && a.naPosseDoEstado) ||
  (!a.natureza.publico && a.interesseRelevante82 && a.proprietarioConsente)

/-- Source: Lei 107/2001 [corpo] art. 83 n.º 3 (vigor 1900-01-01). Must be inventoried: archives and artificial collections covered by art. 80 that are held by the State, or voluntarily presented by their holders when no other reason for inventory is invoked under the general regime. -/
def deveInventariar83 (a : Arquivo83) : Bool :=
  a.abrangidoArt80 && (a.posseOuGuardaDoEstado || (a.apresentadoVoluntariamente && !a.outroMotivoInventariacao))

/-- Source: Lei 107/2001 [corpo] art. 83 n.º 4 (vigor 1900-01-01). Each archive inventoried or presented for inventory must be described in accordance with the General International Standards of Archival Description. -/
def descricaoNormalizadaObrigatoria83 (inventariado apresentadoParaInventario : Bool) : Bool :=
  inventariado || apresentadoParaInventario

/-- A regional or municipal public archive kept permanently and more than 100 years old falls under
n.º 1 b) and n.º 2 a). -/
theorem arquivo_publico_nao_nacional_antigo_duas_classes (a : Arquivo83)
    (h1 : a.natureza = .publicoRegional ∨ a.natureza = .publicoMunicipal)
    (h2 : a.conservadoPermanenteAposAvaliacao = true) (h3 : 100 < a.anos) :
    deveClassificarNacional83 a = true ∧ deveClassificarPublico83 a = true := by
  rcases h1 with h1 | h1 <;>
    simp [deveClassificarNacional83, deveClassificarPublico83, Natureza83.publico, h1, h2, h3]

/-! ## Art. 85, 86, 87 — bibliographic heritage -/

/-- Holder of bibliographic goods. -/
inductive Detentor85 | pessoaColectivaPublica | pessoaColectivaUtilidadePublica | privado
  deriving DecidableEq, Repr

/-- Bibliographic species, collection or fund, as far as art. 85 n.ºs 1 and 2 look at it. -/
structure Bib85 where
  detentor : Detentor85
  /-- literary collection or estate (colecção ou espólio literário) -/
  colecaoOuEspolioLiterario : Bool
  /-- years since produced or assembled -/
  anos : Nat
  /-- another value was invoked for its inventory -/
  outroValorInvocado : Bool

/-- Source: Lei 107/2001 [corpo] art. 85 n.ºs 1 and 2 (vigor 1900-01-01). Part of the bibliographic heritage: everything held by public legal persons, whatever the date; what is held by legal persons of public utility if produced or assembled more than 25 years ago, and their literary collections; what is held privately if more than 50 years old, and literary collections; the last two unless another value is invoked for the inventory. -/
def integraBibliografico85 (b : Bib85) : Bool :=
  match b.detentor with
  | .pessoaColectivaPublica => true
  | .pessoaColectivaUtilidadePublica => !b.outroValorInvocado && (decide (25 < b.anos) || b.colecaoOuEspolioLiterario)
  | .privado => !b.outroValorInvocado && (decide (50 < b.anos) || b.colecaoOuEspolioLiterario)

/-- The special characteristics of art. 85 n.º 3 a) to d). -/
structure Especie85 where
  /-- special value of civilisation or culture -/
  valorEspecial : Bool
  manuscritoNotavel : Bool
  impressoRaro : Bool
  /-- autograph manuscripts and documents of the working techniques and habits of notable authors -/
  autografoOuRegistoDeTrabalho : Bool
  /-- collections and estates of notable authors seen as universalities of fact -/
  colecaoOuEspolioDeAutorNotavel : Bool

/-- Source: Lei 107/2001 [corpo] art. 85 n.º 3 (vigor 1900-01-01). One of the characteristics a) to d) that arts. 86 and 87 refer to. -/
def temCaracteristica85n3 (e : Especie85) : Bool :=
  e.manuscritoNotavel || e.impressoRaro || e.autografoOuRegistoDeTrabalho || e.colecaoOuEspolioDeAutorNotavel

/-- Source: Lei 107/2001 [corpo] art. 85 n.º 3 (vigor 1900-01-01). Bibliographic species may be classified if of special value of civilisation or culture, in particular those with one of the four characteristics. -/
def podeSerClassificada85 (e : Especie85) : Bool := e.valorEspecial || temCaracteristica85n3 e

/-- Bibliographic species as arts. 86 and 87 see it. -/
structure EspecieBib where
  car : Especie85
  naPosseDoEstado : Bool
  /-- registered as held by the State -/
  registadaComoDoEstado : Bool
  pertenceAEntidadePrivada : Bool
  /-- number of copies in libraries or collections held by public bodies, if known -/
  exemplaresPublicos : Option Nat
  impressaEmPortugal : Bool
  anoImpressao : Nat
  prelosClandestinos : Bool

/-- A collection or fund, as arts. 86 c) and 87 c) see it. -/
structure ColecaoBib where
  /-- years since it was assembled -/
  anosReunida : Nat
  pertenceuAInstituicaoOuPessoaNotavel : Bool
  /-- can help to recognise that institution or person -/
  contribuiParaReconhecimento : Bool

/-- Source: Lei 107/2001 [corpo] art. 86 b) (vigor 1900-01-01). It is known that public libraries or
collections have no more than one copy. -/
def noMaximoUmExemplar86 (e : EspecieBib) : Bool := e.exemplaresPublicos.any fun n => decide (n ≤ 1)

/-- Source: Lei 107/2001 [corpo] art. 86 a) and b) (vigor 1900-01-01). Species with a characteristic
of art. 85 n.º 3 must be classified as of national interest if held by the State and registered as
such, or if held by private entities and there is no more than one copy in public libraries or
collections. -/
def deveNacional86Especie (e : EspecieBib) : Bool :=
  temCaracteristica85n3 e.car &&
    ((e.naPosseDoEstado && e.registadaComoDoEstado) ||
      (e.pertenceAEntidadePrivada && noMaximoUmExemplar86 e))

/-- Source: Lei 107/2001 [corpo] art. 86 c) (vigor 1900-01-01). Collections and funds assembled more than 200 years ago that belonged to institutions or persons notable for their activity or work must be classified as of national interest, insofar as they can contribute to recognising them. -/
def deveNacional86Colecao (c : ColecaoBib) : Bool :=
  decide (200 < c.anosReunida) && c.pertenceuAInstituicaoOuPessoaNotavel && c.contribuiParaReconhecimento

/-- Source: Lei 107/2001 [corpo] art. 87 n.º 2 (vigor 1900-01-01). Presumption that more than three copies exist: works printed in Portugal after 1935, unless from clandestine presses. -/
def presumeMaisDeTres87 (e : EspecieBib) : Bool :=
  e.impressaEmPortugal && decide (1935 < e.anoImpressao) && !e.prelosClandestinos

/-- Source: Lei 107/2001 [corpo] art. 87 n.º 1 b) and n.º 2 (vigor 1900-01-01). There are not at least three copies in public libraries or collections: a known number below three, or an unknown number with no presumption of more than three. -/
def faltamTresExemplares87 (e : EspecieBib) : Bool :=
  match e.exemplaresPublicos with
  | some n => decide (n < 3)
  | none => !presumeMaisDeTres87 e

/-- Source: Lei 107/2001 [corpo] art. 87 n.º 1 a) and b) (vigor 1900-01-01). Species with a characteristic of art. 85 n.º 3 must be classified as of public interest if held by the State, or if held by private entities and there are not at least three copies in public libraries or collections. -/
def devePublico87Especie (e : EspecieBib) : Bool :=
  temCaracteristica85n3 e.car &&
    (e.naPosseDoEstado || (e.pertenceAEntidadePrivada && faltamTresExemplares87 e))

/-- Source: Lei 107/2001 [corpo] art. 87 n.º 1 c) (vigor 1900-01-01). Collections and funds assembled more than 150 years ago that belonged to notable institutions or persons must be classified as of public interest, insofar as they can contribute to recognising them. -/
def devePublico87Colecao (c : ColecaoBib) : Bool :=
  decide (150 < c.anosReunida) && c.pertenceuAInstituicaoOuPessoaNotavel && c.contribuiParaReconhecimento

/-- A private species with a characteristic and at most one known public copy falls under art. 86 b) and art. 87 n.º 1 b). -/
theorem sobreposicao_86b_87b (e : EspecieBib) (h1 : temCaracteristica85n3 e.car = true)
    (h2 : e.pertenceAEntidadePrivada = true) (n : Nat) (hn : e.exemplaresPublicos = some n) (h3 : n ≤ 1) :
    deveNacional86Especie e = true ∧ devePublico87Especie e = true := by
  simp [deveNacional86Especie, devePublico87Especie, noMaximoUmExemplar86, faltamTresExemplares87,
    h1, h2, hn]
  omega

/-- Whatever arts. 86 a) and b) catch is also caught by art. 87 n.º 1 a) and b), also when the
number of copies is unknown. -/
theorem especie_86_implica_87 (e : EspecieBib) (h : deveNacional86Especie e = true) :
    devePublico87Especie e = true := by
  cases hn : e.exemplaresPublicos <;>
    simp_all [deveNacional86Especie, devePublico87Especie, noMaximoUmExemplar86,
      faltamTresExemplares87]
  rcases h.2 with h | h
  · exact .inl h.1
  · exact .inr ⟨h.1, by omega⟩

/-- A known number of copies overrides the presumption of n.º 2. -/
theorem numero_conhecido_vence_presuncao (e : EspecieBib) (n : Nat) (hn : e.exemplaresPublicos = some n)
    (_hp : presumeMaisDeTres87 e = true) (h : n < 3) : faltamTresExemplares87 e = true := by
  simp [faltamTresExemplares87, hn, h]

/-- Exactly three copies: art. 87 n.º 1 b) does not apply. -/
theorem tres_exemplares_nao_basta (e : EspecieBib) (hn : e.exemplaresPublicos = some 3) :
    faltamTresExemplares87 e = false := by
  simp [faltamTresExemplares87, hn]

/-- Any collection that art. 86 c) catches is also caught by art. 87 c) (the periods are nested). -/
theorem colecao_86c_implica_87c (c : ColecaoBib) (h : deveNacional86Colecao c = true) : devePublico87Colecao c = true := by
  simp only [deveNacional86Colecao, devePublico87Colecao, Bool.and_eq_true, decide_eq_true_eq] at h ⊢
  obtain ⟨⟨h1, h2⟩, h3⟩ := h
  exact ⟨⟨by omega, h2⟩, h3⟩

/-! ## Art. 90 — photographic heritage -/

/-- Kind of photographic good. -/
inductive Tipo90 | imagem | colecao | serie | fundo
  deriving DecidableEq, Repr

/-- A photographic good with the facts art. 90 looks at. -/
structure Foto90 where
  tipo : Tipo90
  /-- obtained by photographic processes -/
  porProcessoFotografico : Bool
  notavelPorAntiguidade : Bool
  notavelPorQualidadeDoConteudo : Bool
  notavelPorProcessoFotografico : Bool
  notavelPorCaracterInformativo : Bool
  autorNacionalOuEstrangeiroSobrePortugal : Bool
  significadoHistoriaFotografiaNacional : Bool
  significadoHistoriaFotografiaEstrangeira : Bool
  anosPredominantementeEmPortugal : Nat
  relevanteMemoriaColectivaPortuguesa : Bool
  inseridaEmAlbumOuLivroImpresso : Bool
  edicaoPortuguesa : Bool
  /-- foreign edition reproducing works of national authors or by foreigners about Portugal -/
  edicaoEstrangeiraDeObrasNacionaisOuSobrePortugal : Bool
  anoProducao : Nat
  naPosseDoEstado : Bool
  pertenceuAInstituicaoOuPessoaNotavel : Bool
  /-- no copies exist in archives held by public bodies -/
  semExemplaresEmArquivosPublicos : Bool
  apresentadoVoluntariamente : Bool
  outroMotivoInventariacao : Bool

/-- The two readings of the relative clause of art. 90 n.º 1. -/
inductive Leitura90
  /-- images and collections both need to be notable and meet a requisite -/
  | ambos
  /-- only collections, series and funds do -/
  | soColecoes
  deriving DecidableEq, Repr

/-- Source: Lei 107/2001 [corpo] art. 90 n.º 1 (vigor 1900-01-01). Notable by antiquity, quality of the content, process or informative character. -/
def notavel90 (f : Foto90) : Bool :=
  f.notavelPorAntiguidade || f.notavelPorQualidadeDoConteudo || f.notavelPorProcessoFotografico ||
    f.notavelPorCaracterInformativo

/-- Source: Lei 107/2001 [corpo] art. 90 n.º 1 a), b) and c) (vigor 1900-01-01). At least one of the requisites: made by national authors or by foreigners about Portugal; significance for the history of national photography, or of foreign photography if predominantly in Portugal for more than 25 years; relates to events, persons or goods relevant to Portuguese collective memory. -/
def requisito90 (f : Foto90) : Bool :=
  f.autorNacionalOuEstrangeiroSobrePortugal || f.significadoHistoriaFotografiaNacional ||
    (f.significadoHistoriaFotografiaEstrangeira && decide (25 < f.anosPredominantementeEmPortugal)) ||
    f.relevanteMemoriaColectivaPortuguesa

/-- Source: Lei 107/2001 [corpo] art. 90 n.º 1 (vigor 1900-01-01). Photographic heritage: photographic images, and collections, series and funds of them, that are notable and meet at least one requisite (under `soColecoes`, only the collections, series and funds need that). -/
def integra90n1 (l : Leitura90) (f : Foto90) : Bool :=
  f.porProcessoFotografico &&
    (match l with
     | .ambos => notavel90 f && requisito90 f
     | .soColecoes => decide (f.tipo = .imagem) || (notavel90 f && requisito90 f))

/-- Source: Lei 107/2001 [corpo] art. 90 n.º 2 (vigor 1900-01-01). Photographs in albums or printed books are part of the heritage if they meet n.º 1 and are in Portuguese editions, or in foreign editions that reproduce works of national authors or by foreigners about Portugal. -/
def integra90n2 (l : Leitura90) (f : Foto90) : Bool :=
  f.inseridaEmAlbumOuLivroImpresso && integra90n1 l f && (f.edicaoPortuguesa || f.edicaoEstrangeiraDeObrasNacionaisOuSobrePortugal)

/-- Source: Lei 107/2001 [corpo] art. 90 n.ºs 1 and 2 (vigor 1900-01-01). Covered by the provision of n.º 1 or n.º 2. -/
def abrangido90 (l : Leitura90) (f : Foto90) : Bool := integra90n1 l f || integra90n2 l f

/-- Source: Lei 107/2001 [corpo] art. 90 n.º 3 (vigor 1900-01-01). Must be classified as of national interest: photographic goods before 1866 that belonged to a notable institution or person, or are held by the State. -/
def deveNacional90 (l : Leitura90) (f : Foto90) : Bool :=
  abrangido90 l f && decide (f.anoProducao < 1866) && (f.pertenceuAInstituicaoOuPessoaNotavel || f.naPosseDoEstado)

/-- Source: Lei 107/2001 [corpo] art. 90 n.º 4 (vigor 1900-01-01). Must be classified as of public interest: photographic goods after 1865 that are a) before 1881 and held by the State, b) before 1881 with no copies in public archives, or c) more than 100 years old (in years from `hojeAno`) and belonged to a notable institution or person. -/
def devePublico90 (l : Leitura90) (hojeAno : Nat) (f : Foto90) : Bool :=
  abrangido90 l f && decide (1865 < f.anoProducao) &&
    ((decide (f.anoProducao < 1881) && f.naPosseDoEstado) ||
     (decide (f.anoProducao < 1881) && f.semExemplaresEmArquivosPublicos) ||
     (decide (100 < hojeAno - f.anoProducao) && f.pertenceuAInstituicaoOuPessoaNotavel))

/-- Source: Lei 107/2001 [corpo] art. 90 n.º 5 (vigor 1900-01-01). Must be inventoried: photographic funds covered by n.º 1 that are held by the State, voluntarily presented (if no other reason for the inventory is invoked), or belonged to a notable institution or person. -/
def deveInventariar90 (l : Leitura90) (f : Foto90) : Bool :=
  decide (f.tipo = .fundo) && integra90n1 l f &&
    (f.naPosseDoEstado || (f.apresentadoVoluntariamente && !f.outroMotivoInventariacao) ||
      f.pertenceuAInstituicaoOuPessoaNotavel)

/-- N.º 2 adds nothing to n.º 1: whatever it covers n.º 1 already covers. -/
theorem n2_implica_n1 (l : Leitura90) (f : Foto90) (h : integra90n2 l f = true) : integra90n1 l f = true := by
  simp [integra90n2] at h
  exact h.1.2

/-- Every year is in exactly one of the groups of n.º 3 (before 1866) and n.º 4 (after 1865). -/
theorem n3_n4_particao (f : Foto90) : (f.anoProducao < 1866) ↔ ¬ (1865 < f.anoProducao) := by omega

/-- A photograph from before 1866 is never a case of n.º 4. -/
theorem n3_exclui_n4 (l : Leitura90) (h : Nat) (f : Foto90) (hy : f.anoProducao < 1866) :
    devePublico90 l h f = false := by
  have : ¬ (1865 < f.anoProducao) := by omega
  simp [devePublico90, this]

/-- The two readings of n.º 1 differ for an unremarkable single photograph. -/
theorem leituras90_divergem :
    ∃ f : Foto90, integra90n1 .soColecoes f = true ∧ integra90n1 .ambos f = false :=
  ⟨⟨.imagem, true, false, false, false, false, false, false, false, 0, false, false, false, false, 1900,
    false, false, false, false, false⟩, by decide, by decide⟩

/-! ## Art. 94 — competence -/

/-- Entities with competence over classification and inventory. -/
inductive Entidade | estado | regiaoAutonoma | municipio
  deriving DecidableEq, Repr

/-- Source: Lei 107/2001 [corpo] art. 94 n.ºs 1 and 5 (vigor 1900-01-01). Competence to classify: national interest, the State; public interest, the State or the Autonomous Region where the good is; municipal interest, the municipalities; goods of churches and other religious communities are classified exclusively by the State and the Autonomous Regions. -/
def competenteClassificar94 (g : Grau) (e : Entidade) (bemNaRegiaoAutonoma pertenceAIgrejaOuComunidadeReligiosa : Bool) : Bool :=
  (match g, e with
   | .nacional, .estado => true
   | .publico, .estado => true
   | .publico, .regiaoAutonoma => bemNaRegiaoAutonoma
   | .municipal, .municipio => true
   | _, _ => false) &&
  !(pertenceAIgrejaOuComunidadeReligiosa && decide (e = .municipio))

/-- Source: Lei 107/2001 [corpo] art. 94 n.º 2 (vigor 1900-01-01). A classification by a municipality must be preceded by the opinion of the competent State bodies, or of the Autonomous Region if the municipality is there. -/
def parecerNecessario94 (e : Entidade) (g : Grau) : Bool := decide (e = .municipio) && decide (g = .municipal)

/-- The state of the opinion required by art. 94 n.º 2. -/
inductive Parecer | favoravel | desfavoravel | pendente
  deriving DecidableEq, Repr

/-- Source: Lei 107/2001 [corpo] art. 94 n.º 3 (vigor 1900-01-01). Last of the 45 (working) days of
the competent body. -/
def fimPrazoParecer94 (pedido : Nat) : Nat := cpaEnd calendario false pedido 45

/-- Source: Lei 107/2001 [corpo] art. 94 n.º 3 (vigor 1900-01-01). The opinion on day `hoje`. The
silence of the competent body for 45 days counts as a favourable opinion, if development legislation
does not provide otherwise; `emitido` is the day of the opinion and whether it is favourable. -/
def parecer94 (legislacaoDiversa : Bool) (pedido hoje : Nat) (emitido : Option (Nat × Bool)) :
    Parecer :=
  let conta := fun (e : Nat × Bool) =>
    decide (e.1 ≤ hoje) && (legislacaoDiversa || decide (e.1 ≤ fimPrazoParecer94 pedido))
  match emitido.filter conta with
  | some (_, favoravel) => if favoravel then .favoravel else .desfavoravel
  | none =>
    if !legislacaoDiversa && decide (fimPrazoParecer94 pedido < hoje) then .favoravel else .pendente

/-- Source: Lei 107/2001 [corpo] art. 94 n.º 4 (vigor 1900-01-01). Records of classification of the Autonomous Regions are communicated to the State; those of the municipalities to the State, or to the State and the Autonomous Region if the municipality is there. -/
def comunicarRegistoA94 (origem : Entidade) (municipioNaRegiaoAutonoma : Bool) : List Entidade :=
  match origem with
  | .estado => []
  | .regiaoAutonoma => [.estado]
  | .municipio => if municipioNaRegiaoAutonoma then [.estado, .regiaoAutonoma] else [.estado]

/-- Source: Lei 107/2001 [corpo] art. 94 n.º 6 (vigor 1900-01-01). Inventory is the competence of
the State, the Autonomous Regions and the municipalities. -/
def competenteInventariar94 : Entidade → Bool
  | .estado | .regiaoAutonoma | .municipio => true

/-- Source: Lei 107/2001 [corpo] art. 94 n.º 6 (vigor 1900-01-01). The inventory must use
standardised and intercommunicating databases. It is a duty on the way to do it, not a condition of
the competence. -/
def inventariacaoConforme94 (basesNormalizadas basesIntercomunicaveis : Bool) : Bool :=
  basesNormalizadas && basesIntercomunicaveis

/-- Source: Lei 107/2001 [corpo] art. 94 n.º 7 (vigor 1900-01-01). The competence to classify or inventory includes that of issuing acts in the opposite sense (declassification, removal from the inventory). -/
def competenteDesclassificar94 (g : Grau) (e : Entidade) (bemNaRegiaoAutonoma igreja : Bool) : Bool :=
  competenteClassificar94 g e bemNaRegiaoAutonoma igreja

/-- No entity may classify a church good as of municipal interest: the municipalities are excluded by n.º 5 and no other entity has competence for that degree. -/
theorem igreja_nao_municipal (e : Entidade) (r : Bool) :
    competenteClassificar94 .municipal e r true = false := by
  cases e <;> simp [competenteClassificar94]

theorem silencio_45_dias (pedido hoje : Nat) :
    parecer94 false pedido hoje none = .favoravel ↔ fimPrazoParecer94 pedido < hoje := by
  simp [parecer94]

/-- An unfavourable opinion given after the 45 days does not undo the favourable one of the
silence. -/
theorem parecer_tardio_nao_conta (pedido hoje d : Nat) (h : fimPrazoParecer94 pedido < d)
    (hh : d ≤ hoje) : parecer94 false pedido hoje (some (d, false)) = .favoravel := by
  have h1 : ¬ d ≤ fimPrazoParecer94 pedido := by omega
  have h2 : fimPrazoParecer94 pedido < hoje := by omega
  simp [parecer94, Option.filter, h1, h2]

/-- Opinion asked for on 6 January 2025: an unfavourable one counts until 10 March, and only from
the day on which it is given. -/
example :
    let parecer := fun hoje d : Date =>
      parecer94 false (Date.toDays ⟨2025, 1, 6⟩) hoje.toDays (some (d.toDays, false))
    parecer ⟨2025, 4, 1⟩ ⟨2025, 3, 10⟩ = .desfavoravel ∧
      parecer ⟨2025, 4, 1⟩ ⟨2025, 3, 11⟩ = .favoravel ∧
      parecer ⟨2025, 2, 3⟩ ⟨2025, 3, 10⟩ = .pendente := by decide +kernel

/-! ## Arts. 101, 102, 103 — crimes -/

/-- Maximum of a penal frame: prison in months or a fine in days, one or the other. -/
structure Moldura where
  prisaoMaxMeses : Nat
  multaMaxDias : Nat
  deriving DecidableEq, Repr

/-- A penalty imposed. -/
inductive Pena | prisaoMeses (n : Nat) | multaDias (n : Nat)

/-- A penalty is within the frame. -/
def Moldura.admite (m : Moldura) : Pena → Bool
  | .prisaoMeses n => decide (n ≤ m.prisaoMaxMeses)
  | .multaDias n => decide (n ≤ m.multaMaxDias)

/-- Source: Lei 107/2001 [corpo] art. 101 (vigor 1900-01-01). Removal of a classified immovable, or one in course of classification, outside the conditions of art. 48: prison up to 3 years or a fine up to 360 days. -/
def molduraDeslocamento101 : Moldura := ⟨36, 360⟩

/-- Source: Lei 107/2001 [corpo] art. 101 (vigor 1900-01-01). The crime is committed by whoever removes such an immovable outside the conditions of art. 48. -/
def crimeDeslocamento101 (imovelClassificadoOuEmVias foraDasCondicoes48 : Bool) : Bool :=
  imovelClassificadoOuEmVias && foraDasCondicoes48

/-- Whether the offender acted with intent or negligently. -/
inductive Culpa | dolo | negligencia
  deriving DecidableEq, Repr

/-- Source: Lei 107/2001 [corpo] art. 102 n.ºs 1 and 2 (vigor 1900-01-01). Illicit export of goods of national interest: prison up to 5 years or a fine up to 600 days; if negligent, prison up to 1 year or a fine up to 120 days. -/
def molduraExportacao102 : Culpa → Moldura
  | .dolo => ⟨60, 600⟩
  | .negligencia => ⟨12, 120⟩

/-- Source: Lei 107/2001 [corpo] art. 102 n.º 1 (vigor 1900-01-01). The crime is committed by whoever exports or ships a good classified as of national interest, or in course of classification as such, outside the cases of art. 65 n.ºs 2 or 3 (`autorizado65n2ou3`). -/
def crimeExportacao102 (nacionalOuEmViasComoTal autorizado65n2ou3 : Bool) : Bool :=
  nacionalOuEmViasComoTal && !autorizado65n2ou3

/-- Source: Lei 107/2001 [corpo] art. 103 (vigor 1900-01-01). Destruction of archaeological traces, goods or indications: prison up to 3 years or a fine up to 360 days. -/
def molduraDestruicao103 : Moldura := ⟨36, 360⟩

/-- Source: Lei 107/2001 [corpo] art. 103 (vigor 1900-01-01). The crime is committed by whoever destroys archaeological traces, goods or indications by not observing legal or regulatory provisions or limiting measures decreed under the act. -/
def crimeDestruicao103 (destruiuVestigiosArqueologicos inobservouDisposicoesOuProvidencias : Bool) : Bool :=
  destruiuVestigiosArqueologicos && inobservouDisposicoesOuProvidencias

theorem negligencia_mais_leve (n : Nat) :
    (molduraExportacao102 .negligencia).admite (.prisaoMeses n) = true →
    (molduraExportacao102 .dolo).admite (.prisaoMeses n) = true := by
  simp [Moldura.admite, molduraExportacao102]
  omega

theorem exportacao_mais_grave_que_deslocamento :
    molduraDeslocamento101.prisaoMaxMeses < (molduraExportacao102 .dolo).prisaoMaxMeses ∧
    molduraDeslocamento101.multaMaxDias < (molduraExportacao102 .dolo).multaMaxDias := by decide

/-! ## Arts. 104, 105 — coimas -/

/-- Offender: natural or legal person. -/
inductive Agente | singular | colectiva
  deriving DecidableEq, Repr

/-- A coima frame in escudos. -/
structure Coima where
  minimo : Nat
  maximo : Nat
  deriving DecidableEq, Repr

/-- The breaches that arts. 104 and 105 list. -/
inductive Violacao
  /-- removal or demolition outside arts. 48 and 49 -/
  | deslocamentoOuDemolicao
  /-- works carried out after an embargo under art. 47 n.º 1 -/
  | obraEmbargada
  | exportacaoViolando65
  | art64n1
  | art45n3 | art51 | art75n6
  /-- regime of presenting the export licence outside the customs territory of the Union -/
  | licencaExportacaoUE
  | art32 | art36n1 | art36n2 | art57 | art78n1
  | art68n1
  | exportacaoViolando66n1 | exportacaoViolando66n5
  deriving DecidableEq, Repr

/-- The facts of the good and of the case that arts. 104 and 105 look at. -/
structure Contexto where
  /-- the good is an immovable -/
  imovel : Bool
  /-- classified, or in course of classification -/
  classificadoOuEmVias : Bool
  /-- classified as of public interest -/
  interessePublico : Bool
  /-- classified as of municipal interest -/
  interesseMunicipal : Bool
  /-- calculable economic benefit of the agent, in escudos -/
  beneficioCalculavel : Option Nat

/-- Source: Lei 107/2001 [corpo] art. 104 a), b), c) and d) (vigor 1900-01-01). Especially serious offences: a) removal or demolition of classified immovables, or ones in course of classification, outside arts. 48 and 49; b) works carried out after an embargo; c) export or expedition of classified goods, or ones in course of classification, in breach of art. 65; d) breach of art. 64 n.º 1 when the agent draws a calculable economic benefit above 20 000 000$00. -/
def especialmenteGrave104 (v : Violacao) (c : Contexto) : Bool :=
  match v with
  | .deslocamentoOuDemolicao => c.imovel && c.classificadoOuEmVias
  | .obraEmbargada => true
  | .exportacaoViolando65 => c.classificadoOuEmVias
  | .art64n1 => (match c.beneficioCalculavel with | some b => decide (20000000 < b) | none => false)
  | _ => false

/-- Source: Lei 107/2001 [corpo] art. 104 (vigor 1900-01-01). Coima frame in escudos: 500 000$00 to 5 000 000$00 for natural persons, 5 000 000$00 to 100 000 000$00 for legal persons. -/
def coima104 : Agente → Coima
  | .singular => ⟨500000, 5000000⟩
  | .colectiva => ⟨5000000, 100000000⟩

/-- Serious offences, by the alíneas of art. 105. Art. 106 a) takes out arts. 32 and 36 for goods of
municipal interest.
Source: Lei 107/2001 [corpo] art. 105 a), b), c) and d) and art. 106 a) (vigor 1900-01-01). -/
def grave105 (v : Violacao) (c : Contexto) : Bool :=
  match v with
  | .art45n3 | .art51 | .art75n6 | .licencaExportacaoUE => true
  | .art32 | .art36n1 | .art36n2 => !c.interesseMunicipal
  | .art57 | .art78n1 => true
  | .art64n1 => !especialmenteGrave104 .art64n1 c
  | .art68n1 => true
  | .deslocamentoOuDemolicao | .obraEmbargada => c.interessePublico
  | .exportacaoViolando66n1 | .exportacaoViolando66n5 => c.interessePublico
  | .exportacaoViolando65 => false

/-- Source: Lei 107/2001 [corpo] art. 105 (vigor 1900-01-01). Coima frame in escudos: 350 000$00 to 3 500 000$00 for natural persons, 3 500 000$00 to 20 000 000$00 for legal persons. -/
def coima105 : Agente → Coima
  | .singular => ⟨350000, 3500000⟩
  | .colectiva => ⟨3500000, 20000000⟩

/-- Source: Lei 107/2001 [corpo] art. 104 and art. 105 (vigor 1900-01-01). All the coima frames that
arts. 104 and 105 give for a breach. -/
def enquadramentos (v : Violacao) (c : Contexto) (a : Agente) : List Coima :=
  (if especialmenteGrave104 v c then [coima104 a] else []) ++ (if grave105 v c then [coima105 a] else [])

theorem coima104_mais_grave (a : Agente) :
    (coima105 a).minimo < (coima104 a).minimo ∧ (coima105 a).maximo < (coima104 a).maximo := by
  cases a <;> decide

/-- Art. 64 n.º 1 is either especially serious (benefit above 20 000 000$00) or serious, never both and never neither. -/
theorem art64n1_particao (c : Contexto) :
    (especialmenteGrave104 .art64n1 c = true) ↔ (grave105 .art64n1 c = false) := by
  simp [grave105]

/-- Finding that depends on the reading. Removal or demolition of an immovable classified as of
public interest: both arts. 104 a) and 105 d) describe it, with different frames. No defect if art.
105 d) is the special rule for the goods of public interest. -/
theorem sobreposicao_104_105d (c : Contexto) (h1 : c.imovel = true) (h2 : c.classificadoOuEmVias = true)
    (h3 : c.interessePublico = true) (a : Agente) :
    enquadramentos .deslocamentoOuDemolicao c a = [coima104 a, coima105 a] ∧ coima104 a ≠ coima105 a := by
  refine ⟨by simp [enquadramentos, especialmenteGrave104, grave105, h1, h2, h3], ?_⟩
  cases a <;> decide

/-- The same for works carried out after an embargo, of any good classified as of public interest. -/
theorem sobreposicao_obra_embargada (c : Contexto) (h3 : c.interessePublico = true) (a : Agente) :
    enquadramentos .obraEmbargada c a = [coima104 a, coima105 a] := by
  simp [enquadramentos, especialmenteGrave104, grave105, h3]

/-- Failing to communicate a succession is a serious offence, and art. 104 never reaches it, unless
the good is classified as of municipal interest. -/
theorem so_105_para_comunicacoes (c : Contexto) (a : Agente) (h : c.interesseMunicipal = false) :
    enquadramentos .art36n2 c a = [coima105 a] := by
  simp [enquadramentos, especialmenteGrave104, grave105, h]

/-- For a good of municipal interest neither article applies: the frame is that of art. 106 a). -/
theorem interesse_municipal_fora_do_105 (c : Contexto) (a : Agente) (v : Violacao)
    (hv : v = .art32 ∨ v = .art36n1 ∨ v = .art36n2) (h : c.interesseMunicipal = true) :
    enquadramentos v c a = [] := by
  rcases hv with rfl | rfl | rfl <;> simp [enquadramentos, especialmenteGrave104, grave105, h]

/-- Offences in art. 105 d) for goods of public interest that art. 104 does not list: export under art. 66. -/
theorem exportacao66_so_105d (c : Contexto) (a : Agente) (h : c.interessePublico = true) :
    enquadramentos .exportacaoViolando66n1 c a = [coima105 a] := by
  simp [enquadramentos, especialmenteGrave104, grave105, h]

end Law.Acts.Lei_107_2001.P001
