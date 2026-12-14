import Law.Common

/-!
# DL 23/2010 (cogeração): contra-ordenações, sanções acessórias, transitional deadlines, taxas

## Articles formalized
Decree (ctx `decreto`): 31 (coima frames, natural persons, negligence, attempt, split of proceeds),
32 (accessory sanctions: maximum duration, publicity), 35 (paper filing until the electronic platform works),
36 (EEGO start deadline), 37 n.º 4 (payment of taxas within 10 days).

## Modelling choices and readings
* Art. 31 n.º 1: each infraction listed is mapped to its alínea (a-d). Money in cents.
* n.º 2: natural persons: minimum 100 euros, maximum 800 / 2000 / 2800 / 3700 euros for alíneas a/b/c/d.
* n.º 3: negligence halves both limits. n.º 2 and 3 can both apply; the text gives no order. Main reading
  (`frame`): first the natural-person limits, then halve (so min 50 euros). Alternative reading
  (`frameAlt`): halve the legal frame, then substitute the natural-person limits (min 100, max not halved).
  `readings_differ` shows the two give different frames in every case where both apply.
* n.º 4: attempt is punishable only for art. 18 n.º 1 a)-d) and art. 28 n.º 3 b), c); the penalty is the
  consummated frame "especialmente atenuada". The statute does not give the attenuation, so it is a parameter
  (`atenuar`), applied after the natural-person and negligence adjustments.
* n.º 5 (DGEG competence) is organisational and not encoded. n.º 6: 60 % State, 40 % licensing entity, exact in
  units of 10⁻⁵ cent (no rounding rule in the text).
* Art. 32: n.º 1 sanctions are applied "em função da gravidade e da culpa" (judgment: a `Bool` input);
  n.º 2 maximum two years (24 months) from the final conviction decision; n.º 3 publicity in any case of art. 31 n.º 1.
* Art. 35: "até à completa operacionalidade ... prazo máximo de 18 meses": months counted from entry into force,
  an input. The 18 months are a target for operationality; the article does not say what follows if it is missed.
* Art. 36: "no prazo máximo de 30 dias após a entrada em vigor": calendar days, inclusive of the 30th day.
* Art. 37: only n.º 4 is computable (10 days after notification, "no prazo de" read inclusive of day 10, and only
  when autoliquidação is not provided). n.º 1-2 (portaria), 3 (receita da DGEG) and 5 (execução fiscal) are not encoded.

## Findings
None.

## Left out
Art. 31 n.º 5; art. 37 n.º 1-3 and 5; the content of the attenuation in n.º 4.
-/

namespace Law.Acts.DL_23_2010.P012

open Law

/-! ## Art. 31 -/

/-- Alíneas of art. 31 n.º 1. -/
inductive Alinea | a | b | c | d
  deriving DecidableEq, Repr

/-- The infractions listed in art. 31 n.º 1. -/
inductive Infracao
  | art19n1 | art24n4 | art28n1 | art28n2
  | art18n1a | art18n1b | art18n1c | art18n1d
  | art19An4 | art19Bn1 | art19Bn2 | art28n3b | art28n3c
  | cogeracaoSemTitulo | art18An2
  deriving DecidableEq, Repr

/-- Source: DL 23/2010 [decreto] art. 31 n.º 1 (vigor 2015-05-05). Alínea of art. 31 n.º 1 under which each infraction falls. -/
def alinea : Infracao → Alinea
  | .art19n1 => .a
  | .art24n4 | .art28n1 | .art28n2 => .b
  | .art18n1a | .art18n1b | .art18n1c | .art18n1d | .art19An4 | .art19Bn1 | .art19Bn2
  | .art28n3b | .art28n3c => .c
  | .cogeracaoSemTitulo | .art18An2 => .d

/-- A coima frame in cents. -/
structure Frame where
  min : Cents
  max : Cents
  deriving DecidableEq, Repr

/-- Source: DL 23/2010 [decreto] art. 31 n.º 1 a)-d) (vigor 2015-05-05). Coima limits: 150-1500, 350-4000, 500-10000, 4000-44800 euros. -/
def baseFrame : Alinea → Frame
  | .a => ⟨15000, 150000⟩
  | .b => ⟨35000, 400000⟩
  | .c => ⟨50000, 1000000⟩
  | .d => ⟨400000, 4480000⟩

/-- Who commits the infraction. -/
inductive Agente | singular | coletiva
  deriving DecidableEq, Repr

/-- Source: DL 23/2010 [decreto] art. 31 n.º 2 (vigor 2015-05-05). Natural-person limits: minimum 100 euros, maximum 800/2000/2800/3700 euros for a/b/c/d. -/
def singularFrame : Alinea → Frame
  | .a => ⟨10000, 80000⟩
  | .b => ⟨10000, 200000⟩
  | .c => ⟨10000, 280000⟩
  | .d => ⟨10000, 370000⟩

/-- Source: DL 23/2010 [decreto] art. 31 n.º 2 (vigor 2015-05-05). Frame after the natural-person rule, before negligence. -/
def agentFrame (al : Alinea) : Agente → Frame
  | .singular => singularFrame al
  | .coletiva => baseFrame al

/-- Source: DL 23/2010 [decreto] art. 31 n.º 3 (vigor 2015-05-05). Negligence: both limits are halved. -/
def halve (f : Frame) : Frame := ⟨f.min / 2, f.max / 2⟩

/-- Source: DL 23/2010 [decreto] art. 31 n.º 2 e 3 (vigor 2015-05-05). Frame for a consummated infraction, natural-person limits first, then halved if negligent. -/
def frame (i : Infracao) (ag : Agente) (negligente : Bool) : Frame :=
  let f := agentFrame (alinea i) ag
  if negligente then halve f else f

/-- Source: DL 23/2010 [decreto] art. 31 n.º 2 e 3 (vigor 2015-05-05). Alternative reading: halve the legal frame first, then substitute the natural-person limits. -/
def frameAlt (i : Infracao) (ag : Agente) (negligente : Bool) : Frame :=
  let f := if negligente then halve (baseFrame (alinea i)) else baseFrame (alinea i)
  match ag with
  | .singular => singularFrame (alinea i)
  | .coletiva => f

/-- Source: DL 23/2010 [decreto] art. 31 n.º 4 (vigor 2015-05-05). Attempt is punishable only for art. 18 n.º 1 a)-d) and art. 28 n.º 3 b), c). -/
def tentativaPunivel : Infracao → Bool
  | .art18n1a | .art18n1b | .art18n1c | .art18n1d | .art28n3b | .art28n3c => true
  | _ => false

/-- Source: DL 23/2010 [decreto] art. 31 n.º 4 (vigor 2015-05-05). Frame of an attempt: the consummated frame "especialmente atenuada" (`atenuar` is a parameter); none if the attempt is not punishable. -/
def frameTentativa (atenuar : Frame → Frame) (i : Infracao) (ag : Agente) (negligente : Bool) : Option Frame :=
  if tentativaPunivel i then some (atenuar (frame i ag negligente)) else none

/-- Source: DL 23/2010 [decreto] art. 31 n.º 1 a)-d) (vigor 2015-05-05). A coima amount is lawful for a consummated infraction iff it lies in the frame (bounds inclusive). -/
def coimaValida (f : Frame) (valor : Cents) : Prop := f.min ≤ valor ∧ valor ≤ f.max

/-- Source: DL 23/2010 [decreto] art. 31 n.º 6 (vigor 2015-05-05). State share (60 %) of a coima, in units of 10⁻⁵ cent. -/
def partEstado (coima : Cents) : Int := scaled coima 60000

/-- Source: DL 23/2010 [decreto] art. 31 n.º 6 (vigor 2015-05-05). Licensing entity share (40 %) of a coima, in units of 10⁻⁵ cent. -/
def partEntidadeLicenciadora (coima : Cents) : Int := scaled coima 40000

/-- The frame is never empty or inverted, in every case. -/
theorem frame_wellformed (i : Infracao) (ag : Agente) (n : Bool) :
    (frame i ag n).min ≤ (frame i ag n).max := by
  cases i <;> cases ag <;> cases n <;> decide

/-- A natural person never faces a higher maximum than a legal person, with or without negligence. -/
theorem singular_max_le_coletiva (i : Infracao) (n : Bool) :
    (frame i .singular n).max ≤ (frame i .coletiva n).max := by
  cases i <;> cases n <;> decide

/-- Negligence never raises either limit. -/
theorem negligence_lowers (i : Infracao) (ag : Agente) :
    (frame i ag true).min ≤ (frame i ag false).min ∧ (frame i ag true).max ≤ (frame i ag false).max := by
  cases i <;> cases ag <;> decide

/-- Every attempt-punishable infraction is in alínea c): the attempt rule only matters for the 500-10000 euro tier. -/
theorem tentativa_only_c (i : Infracao) (h : tentativaPunivel i = true) : alinea i = .c := by
  cases i <;> simp_all [tentativaPunivel, alinea]

/-- Natural-person minimum (100 euros) is below the legal-person minimum of every alínea, so the natural-person rule only lowers. -/
theorem singular_min_lowers (al : Alinea) : (singularFrame al).min ≤ (baseFrame al).min := by
  cases al <;> decide

/-- The two readings of n.º 2 + n.º 3 differ for every infraction when a natural person acts negligently
(main reading: min 50 euros and halved maximum; alternative: min 100 euros and unhalved natural maximum). -/
theorem readings_differ (i : Infracao) : frame i .singular true ≠ frameAlt i .singular true := by
  cases i <;> decide

/-- For a legal person the two readings coincide. -/
theorem readings_agree_coletiva (i : Infracao) (n : Bool) : frame i .coletiva n = frameAlt i .coletiva n := by
  cases i <;> cases n <;> rfl

/-- The 60 % / 40 % split is exhaustive. -/
theorem split_sums (c : Cents) : partEstado c + partEntidadeLicenciadora c = c * 100000 := by
  unfold partEstado partEntidadeLicenciadora scaled; omega

/-! ## Art. 32 -/

/-- Source: DL 23/2010 [decreto] art. 32 n.º 1 (vigor 1900-01-01). Accessory sanctions may be applied with the coima only given the infraction was committed, in function of gravity and fault (judgment input). -/
def sancaoAcessoriaAplicavel (coimaAplicada gravidadeECulpaJustificam : Bool) : Bool :=
  coimaAplicada && gravidadeECulpaJustificam

/-- Source: DL 23/2010 [decreto] art. 32 n.º 2 (vigor 1900-01-01). Accessory sanction lasts at most two years (24 months), counted from the final conviction decision. -/
def duracaoSancaoValida (meses : Nat) : Prop := meses ≤ 24

/-- Source: DL 23/2010 [decreto] art. 32 n.º 3 (vigor 1900-01-01). Publicity of the punishment is possible in every case of art. 31 n.º 1 (any infraction there), and is decided by the authority applying the coima. -/
def publicidadePossivel (_ : Infracao) (condenado : Bool) : Bool := condenado

/-! ## Art. 35 and 36 -/

/-- Source: DL 23/2010 [decreto] art. 35 (vigor 1900-01-01). Until the electronic platform is fully operational, acts are filed on paper. -/
def suportePapelObrigatorio (plataformaOperacional : Bool) : Bool := !plataformaOperacional

/-- Source: DL 23/2010 [decreto] art. 35 (vigor 1900-01-01). The platform becomes operational within 18 months at most (months since entry into force). -/
def plataformaNoPrazo (mesesAteOperacional : Nat) : Prop := mesesAteOperacional ≤ 18

/-- Source: DL 23/2010 [decreto] art. 36 (vigor 1900-01-01). EEGO starts functions within 30 days after the entry into force (30th day inclusive). -/
def eegoNoPrazo (entradaEmVigor inicio : Date) : Prop :=
  entradaEmVigor ≤ inicio ∧ inicio ≤ entradaEmVigor.addDays 30

/-! ## Art. 37 n.º 4 -/

/-- Source: DL 23/2010 [decreto] art. 37 n.º 4 (vigor 2015-05-05). Last day to pay a taxa: 10 days after notification, unless it is self-assessed (then no such deadline). -/
def prazoPagamentoTaxa (autoliquidacao : Bool) (notificacao : Date) : Option Date :=
  if autoliquidacao then none else some (notificacao.addDays 10)

/-- Source: DL 23/2010 [decreto] art. 37 n.º 4 (vigor 2015-05-05). A taxa payment is in time iff made on or before the tenth day after notification (always, if self-assessment applies). -/
def taxaPagaEmTempo (autoliquidacao : Bool) (notificacao pagamento : Date) : Prop :=
  match prazoPagamentoTaxa autoliquidacao notificacao with
  | none => True
  | some limite => pagamento ≤ limite

end Law.Acts.DL_23_2010.P012
