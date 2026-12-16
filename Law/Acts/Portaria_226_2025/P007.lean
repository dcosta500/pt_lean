import Law.Common

/-!
# Portaria 226/2025 (Regulamento de uniformes dos bombeiros), part 7

## Articles formalized
Decreto: 2 (three-year transition from entry into force, after which non-regulation articles are barred; alterable by
despacho of the Direção Nacional de Bombeiros), 4 (entry into force 30 days after publication).
Anexo: 9 (shirt: stitching, buttons, epaulettes, short-sleeve length band, summer composition, female version),
12 (trousers of uniform n.º 1: hem height, pleats, pockets, belt loops, female version, elastic hems for honour
guards and parades), 15 (shoes, male and female), 18 (honour-guard axe and small axe dimensions), 39 (rank insignia
of the active cadre by career and category), 45 (use of decorations by uniform and occasion).
Triaged: none.

## Modelling choices and readings
* Lengths are in tenths of a millimetre (`Len`), so 0,15 cm = 15, 0,7 cm = 70, 95 cm = 9500. Angles in degrees.
* Arts. 9, 12, 15, 18 are encoded as conformity predicates over a description of the item (measured values and
  counts); colours, fabrics and shapes that are only described in words are `Bool` inputs.
* Art. 4: publication date 2025-05-20 is from the DR header shown by the DB; "30 dias após a sua publicação" is read
  as publication day + 30 calendar days, giving 2025-06-19.
* Art. 2 n.º 1: the transition ends three years after entry into force, same calendar day (2028-06-19); the
  prohibition applies from the day after the end. N.º 2: a despacho may set another end date, only if the
  "necessidade de flexibilizar" and "estritamente necessários" tests (judgement, `Bool`) hold; otherwise it has no
  effect on the end date.
* Art. 39: an insignia is the list of gold-tape widths, the count of silver tapes, whether oblique, the count of gold
  chevrons, and a letter badge. `insignia_injective` proves no two categories of art. 39 share an insignia.
* Art. 45: `decorationAllowed` combines n.º 1, 3, 4, 5. N.º 1 ("é utilizado com medalhas ou fitas") is read as
  permission on uniform n.º 1; n.º 5 (funerals) is the special rule and prevails (`funeral_overrides_n1`).

## Notes (not findings)
* The DB gives "vigor 1900-01-01" for every article; this is a DB artefact (the act was published in 2025).
* 39 n.º 1 opens with a gold tape of 0,7 cm "e galões de cor prateada", yet a) Estagiário has only a silver tape; the
  a)–e) list is read as the operative configuration.
* 39 n.º 2 e)-f): subchefe and chefe gold tapes are 0,8 cm wide, not 0,7 cm as for officers; harmless, the
  careers are different.
* 45 n.º 1 vs n.º 5: uniform n.º 1 at a funeral carries no decoration; lex specialis, not a conflict.

## Findings
None.

## Left out
Figures of anexo II, fabrics and colours beyond `Bool` inputs, the meaning of "composição de verão" and of the
uniform numbers (defined in other articles).
-/

namespace Law.Acts.Portaria_226_2025.P007

open Law

/-! ## Decreto, arts. 2 and 4 -/

/-- Same day `k` years later (Feb 29 → Feb 28 in a common year). -/
def addYears (t : Date) (k : Nat) : Date :=
  let y := t.y + k
  ⟨y, t.m, min t.d (Date.daysInMonth y t.m)⟩

/-- Publication date of Portaria 226/2025 (DR n.º 96/2025, Série I, 2025-05-20), as shown in the DB header. -/
def publicacao : Date := ⟨2025, 5, 20⟩

/-- Source: Portaria 226/2025 [decreto] art. 4 (vigor 1900-01-01). Entry into force 30 days after publication. -/
def entradaEmVigor (pub : Date) : Date := pub.addDays 30

theorem entradaEmVigor_2025 : entradaEmVigor publicacao = ⟨2025, 6, 19⟩ := by decide +kernel

/-- Source: Portaria 226/2025 [decreto] art. 2 n.º 1 (vigor 1900-01-01). Default end of the three-year transition,
counted from entry into force. -/
def fimTransicaoBase (vigor : Date) : Date := addYears vigor 3

/-- Source: Portaria 226/2025 [decreto] art. 2 n.º 2 (vigor 1900-01-01). End of transition after a possible despacho
of the DNB, effective only when the flexibility need and strict necessity tests hold. -/
def fimTransicao (vigor : Date) (despacho : Option Date) (necessidadeFlexibilizar estritamenteNecessario : Bool) :
    Date :=
  match despacho with
  | some d => if necessidadeFlexibilizar && estritamenteNecessario then d else fimTransicaoBase vigor
  | none => fimTransicaoBase vigor

/-- Source: Portaria 226/2025 [decreto] art. 2 n.º 1 (vigor 1900-01-01). Use of an article not provided for in the
Regulamento is permitted on day `t` only if the item is regulation or the transition has not ended. -/
def usoPermitido (previstoNoRegulamento : Bool) (fim t : Date) : Bool :=
  previstoNoRegulamento || decide (t ≤ fim)

theorem fimTransicao_default :
    fimTransicao (entradaEmVigor publicacao) none false false = ⟨2028, 6, 19⟩ := by decide +kernel

/-- A despacho without the n.º 2 justifications does not move the deadline. -/
theorem despacho_sem_fundamento_ineficaz (v d : Date) (a b : Bool) (h : (a && b) = false) :
    fimTransicao v (some d) a b = fimTransicaoBase v := by
  simp [fimTransicao, h]

/-- On the default timetable, non-regulation articles are barred from 2028-06-20 on. -/
theorem nao_previsto_proibido_apos :
    usoPermitido false (fimTransicao (entradaEmVigor publicacao) none false false) ⟨2028, 6, 20⟩ = false ∧
    usoPermitido false (fimTransicao (entradaEmVigor publicacao) none false false) ⟨2028, 6, 19⟩ = true := by
  decide +kernel

/-! ## Anexo, art. 9 — shirt -/

/-- Length in tenths of a millimetre. -/
abbrev Len := Nat

inductive Manga | comprida | meia deriving DecidableEq, Repr

structure Camisa where
  manga : Manga
  feminina : Bool
  corAzulClaraAlgodao : Bool
  pespontoGeral : Len
  pespontoBolsos : Len
  botoesFrente : Nat
  botoesReserva : Nat
  rasgoPestana : Len
  larguraPlatina : Len
  intervaloPlatinaGola : Len
  /-- for the short-sleeve version: distance of the sleeve end above the elbow, arm extended -/
  acimaCotovelo : Len
  pincasCostasPeito : Bool
  deriving Repr

/-- Source: Portaria 226/2025 [anexo] art. 9 n.º 1 (vigor 1900-01-01). Measured characteristics of the shirt:
0,5/0,1 cm stitching, six buttons plus one spare, 2,5 cm sleeve slit, 4 cm epaulettes 1 cm from the collar, short
sleeve ending 5–7 cm above the elbow. Source: Portaria 226/2025 [anexo] art. 9 n.º 3 (vigor 1900-01-01). Female
shirts carry darts on back and chest. -/
def camisaConforme (c : Camisa) : Bool :=
  c.corAzulClaraAlgodao && c.pespontoGeral == 50 && c.pespontoBolsos == 10 &&
  c.botoesFrente == 6 && c.botoesReserva == 1 && c.rasgoPestana == 250 &&
  c.larguraPlatina == 400 && c.intervaloPlatinaGola == 100 &&
  (c.manga == .comprida || (500 ≤ c.acimaCotovelo && c.acimaCotovelo ≤ 700)) &&
  (c.feminina == c.pincasCostasPeito)

/-- Source: Portaria 226/2025 [anexo] art. 9 n.º 2 (vigor 1900-01-01). In the summer composition the shirt is the
short-sleeve one, worn with the collar unbuttoned. -/
def camisaVeraoConforme (c : Camisa) (colarinhoApertado : Bool) : Bool :=
  camisaConforme c && c.manga == .meia && !colarinhoApertado

/-- The short-sleeve tolerance is a closed 2 cm band. -/
theorem meiaManga_banda (c : Camisa) (h : camisaConforme c = true) (hm : c.manga = .meia) :
    500 ≤ c.acimaCotovelo ∧ c.acimaCotovelo ≤ 700 := by
  simp only [camisaConforme, hm, Bool.and_eq_true, beq_iff_eq, decide_eq_true_eq, Bool.or_eq_true] at h
  rcases h with ⟨⟨⟨_, _⟩, h2⟩, _⟩
  rcases h2 with h2 | h2
  · cases h2
  · exact h2

/-! ## Anexo, art. 12 — trousers of uniform n.º 1 -/

inductive Composicao | normal | guardaHonraDesfile deriving DecidableEq, Repr

structure Calcas where
  feminina : Bool
  fazendaAzulEscura : Bool
  orlaAoSolo : Len
  pregasFrente : Nat
  inclinacaoBolsosLaterais : Nat
  bolsosLaterais : Nat
  bolsosTraseiros : Nat
  portinholasTraseiras : Bool
  passadores : Nat
  elasticosBainhas : Bool
  deriving Repr

/-- Source: Portaria 226/2025 [anexo] art. 12 n.º 1 (vigor 1900-01-01). Hem 3 cm off the ground at attention,
four front pleats, two side pockets at 5°, two back pockets, seven belt loops. Source: Portaria 226/2025 [anexo]
art. 12 n.º 2 (vigor 1900-01-01). Female version: no back pockets, only flaps. Source: Portaria 226/2025 [anexo]
art. 12 n.º 3 (vigor 1900-01-01). Elastic hems over boots allowed only for honour guards and parades. -/
def calcasConformes (k : Composicao) (c : Calcas) : Bool :=
  c.fazendaAzulEscura && c.orlaAoSolo == 300 && c.pregasFrente == 4 &&
  c.inclinacaoBolsosLaterais == 5 && c.bolsosLaterais == 2 && c.passadores == 7 &&
  c.portinholasTraseiras &&
  (if c.feminina then c.bolsosTraseiros == 0 else c.bolsosTraseiros == 2) &&
  (!c.elasticosBainhas || k == .guardaHonraDesfile)

theorem elasticos_so_em_desfile (c : Calcas) (h : calcasConformes .normal c = true) :
    c.elasticosBainhas = false := by
  cases he : c.elasticosBainhas <;> simp_all [calcasConformes]

/-! ## Anexo, art. 15 — shoes -/

structure Sapatos where
  feminino : Bool
  pretoCalfe : Bool
  paresFuros : Nat
  alturaSalto : Len
  /-- cut-out depth as a fraction of total length, in quarters -/
  decoteQuartos : Nat
  deriving Repr

/-- Source: Portaria 226/2025 [anexo] art. 15 (vigor 1900-01-01). Male shoes lace through four pairs of eyelets;
female shoes have a 4,5 cm heel and are cut out to three quarters of the length. -/
def sapatosConformes (s : Sapatos) : Bool :=
  s.pretoCalfe &&
  (if s.feminino then s.alturaSalto == 450 && s.decoteQuartos == 3 else s.paresFuros == 4)

/-! ## Anexo, art. 18 — axes -/

inductive Machado | guardaHonra | pequeno deriving DecidableEq, Repr

structure MachadoMedidas where
  cabo : Len
  gumeBico : Len
  larguraRevestimento : Len
  deriving Repr

/-- Source: Portaria 226/2025 [anexo] art. 18 (vigor 1900-01-01). Honour-guard axe: 95 cm handle, 35 cm head;
small axe: 33 cm handle, 18 cm head, handle sheath up to 13 cm wide. -/
def machadoConforme : Machado → MachadoMedidas → Bool
  | .guardaHonra, m => m.cabo == 9500 && m.gumeBico == 3500
  | .pequeno, m => m.cabo == 3300 && m.gumeBico == 1800 && m.larguraRevestimento ≤ 1300

/-- Source: Portaria 226/2025 [anexo] art. 18 (vigor 1900-01-01). Use: the honour-guard axe in honour guards and
parades, the small axe hung from the parade belt. -/
def machadoUsoPermitido : Machado → (guardaHonraOuDesfile cinturaoDesfile : Bool) → Bool
  | .guardaHonra, g, _ => g
  | .pequeno, _, c => c

/-! ## Anexo, art. 39 — rank insignia of the active cadre -/

inductive Categoria
  | ofEstagiario | oficial2 | oficial1 | oficialPrincipal | oficialSuperior
  | bvEstagiario | bombeiro3 | bombeiro2 | bombeiro1 | subchefe | chefe
  | especialista | infante | cadete
  deriving DecidableEq, Repr

inductive Letra | nenhuma | E | I | C deriving DecidableEq, Repr

structure Insignia where
  /-- widths of gold tapes (galões), in tenths of mm -/
  galoesDourados : List Len
  galoesPrateados : Nat
  obliquo : Bool
  divisasDouradas : Nat
  letra : Letra
  deriving DecidableEq, Repr

/-- Source: Portaria 226/2025 [anexo] art. 39 (vigor 1900-01-01). Insignia by category: officer career (n.º 1),
volunteer career (n.º 2), specialist "E" (n.º 3), infantes "I" and cadetes "C" (n.º 4). -/
def insignia : Categoria → Insignia
  | .ofEstagiario     => ⟨[], 1, true, 0, .nenhuma⟩
  | .oficial2         => ⟨[70], 1, false, 0, .nenhuma⟩
  | .oficial1         => ⟨[70], 2, false, 0, .nenhuma⟩
  | .oficialPrincipal => ⟨[70], 3, false, 0, .nenhuma⟩
  | .oficialSuperior  => ⟨[70], 4, false, 0, .nenhuma⟩
  | .bvEstagiario     => ⟨[], 0, false, 1, .nenhuma⟩
  | .bombeiro3        => ⟨[], 0, false, 2, .nenhuma⟩
  | .bombeiro2        => ⟨[], 0, false, 3, .nenhuma⟩
  | .bombeiro1        => ⟨[], 0, false, 4, .nenhuma⟩
  | .subchefe         => ⟨[80], 0, false, 0, .nenhuma⟩
  | .chefe            => ⟨[80, 30], 0, false, 0, .nenhuma⟩
  | .especialista     => ⟨[], 0, false, 0, .E⟩
  | .infante          => ⟨[], 0, false, 0, .I⟩
  | .cadete           => ⟨[], 0, false, 0, .C⟩

/-- Source: Portaria 226/2025 [anexo] art. 39 n.º 1 (vigor 1900-01-01). Spacing between tapes: 0,3 cm between the
gold and the silver tapes, 0,15 cm between silver tapes from oficial de 1.ª upwards. Source: Portaria 226/2025
[anexo] art. 39 n.º 2 (vigor 1900-01-01). Chevrons at 120°–130°, 0,7 cm wide, 0,15 cm apart. -/
structure Espacamentos where
  douradoPrateado : Len := 30
  entrePrateados : Len := 15
  entreDivisas : Len := 15
  larguraDivisa : Len := 70
  anguloDivisaMin : Nat := 120
  anguloDivisaMax : Nat := 130

def allCategorias : List Categoria :=
  [.ofEstagiario, .oficial2, .oficial1, .oficialPrincipal, .oficialSuperior, .bvEstagiario, .bombeiro3,
   .bombeiro2, .bombeiro1, .subchefe, .chefe, .especialista, .infante, .cadete]

theorem allCategorias_complete (c : Categoria) : c ∈ allCategorias := by
  cases c <;> simp [allCategorias]

/-- Every category of art. 39 has a distinct insignia. -/
theorem insignia_injective (a b : Categoria) (h : insignia a = insignia b) : a = b := by
  cases a <;> cases b <;> simp_all [insignia]

/-- Within the officer career (excluding the trainee) rank grows with the number of silver tapes. -/
theorem oficial_prateados_crescem :
    (insignia .oficial2).galoesPrateados < (insignia .oficial1).galoesPrateados ∧
    (insignia .oficial1).galoesPrateados < (insignia .oficialPrincipal).galoesPrateados ∧
    (insignia .oficialPrincipal).galoesPrateados < (insignia .oficialSuperior).galoesPrateados := by decide

/-! ## Anexo, art. 45 — decorations -/

inductive Uniforme | n1 | n2 | outro deriving DecidableEq, Repr

inductive Uso | usarNoUniforme | receberEmMao deriving DecidableEq, Repr

/-- Source: Portaria 226/2025 [anexo] art. 45 (vigor 1900-01-01). Whether a decoration may be worn/handled:
n.º 1 uniform n.º 1 with medals or ribbons; n.º 3 at a conferral no other decoration is worn; n.º 4 with uniform
n.º 2 medals may only be received in hand; n.º 5 no decoration at funerals. -/
def decorationAllowed (u : Uniforme) (uso : Uso) (cerimoniaFunebre : Bool)
    (outraUsadaNoAtoDeReceber : Bool) : Bool :=
  !cerimoniaFunebre && !outraUsadaNoAtoDeReceber &&
  match u, uso with
  | .n1, .usarNoUniforme => true
  | .n1, .receberEmMao => true
  | .n2, .receberEmMao => true
  | .n2, .usarNoUniforme => false
  | .outro, _ => false

/-- Source: Portaria 226/2025 [anexo] art. 45 n.º 2 (vigor 1900-01-01). On the uniform n.º 1 jacket, the lower edge
of the ribbons is 3 cm above the top of the upper-left pocket. -/
def fitasDistanciaBolso : Len := 300

/-- n.º 5 prevails over n.º 1. -/
theorem funeral_overrides_n1 (uso : Uso) (r : Bool) : decorationAllowed .n1 uso true r = false := by
  simp [decorationAllowed]

/-- n.º 4: on uniform n.º 2 a medal can be received in hand but never worn. -/
theorem n2_receber_nao_usar :
    decorationAllowed .n2 .receberEmMao false false = true ∧
    ∀ f r, decorationAllowed .n2 .usarNoUniforme f r = false := by
  refine ⟨rfl, ?_⟩
  intro f r; cases f <;> cases r <;> rfl

end Law.Acts.Portaria_226_2025.P007
