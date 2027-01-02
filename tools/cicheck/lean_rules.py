"""The Lean rules of the checker: allow-lists in a closed universe, and the findings of forbidden_lean."""
import hashlib, re

from .lexer import LETTERLIKE, WORD_FIRST, WORD_REST, Unreadable, strip_comments

ATTRIBUTES = {"simp", "inherit_doc"}         # the attributes main uses; adding one is a change to this file (decisão-humana)
# Lean is read against allow-lists in a closed universe: no import but Law, PtLaw and Gen (they import nothing else, so
# only Init is loaded). A word of COMMAND_WORDS may only start an allowed command at column 0; the rest is checked by
# command_findings. The first words are the same rule as tools/batches.py check; the rest runs code when the module
# compiles (IO in any form, the parsers with an interpolated string, whose {...} is code).
BANNED = set("sorry sorryAx admit apply? axiom native_decide unsafe unsafeCast by_elab run_tac IO BaseIO EIO unsafeIO unsafeBaseIO unsafeEIO s! f! m! println!"
             " throwNamedError throwNamedErrorAt logNamedError logNamedErrorAt logNamedWarning"
             " logNamedWarningAt native ofReduceBool reduceBool reduceNat trustCompiler panic! timeit allocprof evalExpr System on_failure autoParam Lean Syntax OfNat".split())
# and every word that starts with dbg or include_ (include_str reads any file when the module compiles); System is the
# whole namespace of System.FilePath and the like. measured in main, in code outside comments and strings: none of them.
# autoParam T c runs c, a Lean.Syntax, in the interpreter when an argument is elaborated, with no command or tactic; Lean and
# Syntax are its ingredients (main has none of the three). `sleep` is not here: main has a parameter of that name, so only the
# tactic `sleep <num>` fails (SLEEP_NUM).
# OfNat: the decimal of (splits := 200) is elaborated as OfNat.ofNat Nat 200 inst (Lean/Elab/BuiltinTerm.lean:192-210, class in
# Init/Prelude.lean:1219), and a user instance `OfNat Nat 200` is the one found: the interpreter then evaluates the config with
# it (round 9 gate). Of the classes of literals and coercions, only OfNat enters a value that is allowed (main has no use of
# it): `true` of +x is the constant Bool.true (Lean/Elab/Tactic/Config.lean:36), OfScientific is for 200.0 (not matched by
# SPLITS), String and Char literals have no class, and NatCast and Coe* need a type mismatch, which `200 : Nat` does not have.
FORBIDDEN = re.compile(r"Macro\.trace|\(\s*config\s*:=")    # (config := t) is a term the interpreter evaluates
INTEGER = re.compile(r"[1-9][0-9]*")            # the value of maxHeartbeats and maxRecDepth: decimal, so 00, 0x0, 0b0 and 0_0 fail
# Config items are not read from the name of a tactic (an atom, a ' or a letter-like character between the name and the item
# cut that reading short, and Lean's identifier has more characters than a regex of words): everywhere in the code, outside
# comments and strings, each `(x :=` and each `+x` is read and checked. An identifier is Lean's: isIdFirst, isIdRest and
# isLetterLike of Init/Meta.lean (letters, letter-likes, _, digits, ', !, ? and sub-scripts), with dots, and «...».
IDENT_FIRST = f"[A-Za-z_{LETTERLIKE}]"
IDENT_REST = f"[A-Za-z0-9_'!?{LETTERLIKE}\u2080-\u2089\u2090-\u209c\u1d62-\u1d6a\u2c7c]"
IDENT_PART = f"(?:{IDENT_FIRST}{IDENT_REST}*|«x»)"
IDENT = f"{IDENT_PART}(?:\\s*\\.\\s*{IDENT_PART})*"       # spaces around the dots: Lean rejects them, so they fail instead of passing
NAMED_ARG = re.compile(rf"\(\s*({IDENT})\s*:=")
SIGN_PLUS = re.compile(rf"\+(?:({IDENT})|\s*(«x»))")           # + glued to an identifier (or to a «...» that had blanks before it)
OPERAND = re.compile(rf"[A-Za-z0-9_'!?)\]}}⟩»{LETTERLIKE}\u2080-\u2089\u2090-\u209c\u1d62-\u1d6a\u2c7c]")
# The named arguments of functions of the project itself (measured in main: 22 identifiers of `(x :=`, 18 of them here): names
# of arguments of functions and lemmas of the project (and of Init's, as in Nat.lt_of_mul_lt_mul_right (a := d)), allowed by name
# anywhere. None coincides with a field of a *Config* structure of the Init, Std or Lean of 4.23.0 (CONFIG_FIELDS: the
# self-test fails if one does, because `decide (n := 1)` would then be a config item the interpreter evaluates). Not here:
# `have` (3 uses in main) is the keyword of a tactic in parentheses, accepted apart in config_findings: the scanner writes
# «have» as «x», so the escaped identifier cannot pass as the keyword.
NAMED_ARGS = set("L R a b c d d1 d2 f j k l m n n1 n2 p rs".split())
SPLITS = re.compile(r"\s*(0|[1-9][0-9]*)\s*\)")          # grind (splits := 200): the only config item of a tactic that main uses
DISCH = re.compile(r"\s*omega\s*\)")                     # simp (disch := omega): the only discharger of main; any other is a tactic
# `+x` sets a Bool field to true: +kernel and +revert are what main uses, and the only ones allowed after the name of a tactic
# or another item; `+native` would run the compiled code. After an operand a `+x` is a sum (`a+b`, `n+1+i`), and passes only
# for the x of main, SUM_NAMES (b, i): `decide+h` is the tactic with a config item, so it fails. No config field has one letter. `-x` has no rule: it only sets a Bool field to false, evaluates no term, and is
# a negation `-x` in 35 places of main; a config item with a term, `(x := term)`, is caught by NAMED_ARG wherever it is.
PLUS_OPTIONS = {"kernel", "revert"}
SUM_NAMES = {"b", "i"}                         # after an operand, as measured in main: a+b, 1+i
SLEEP_NUM = re.compile(r"\s+[0-9]")            # after the word sleep: the tactic `sleep <num>` (IO.sleep); num is decimal, 0x, 0b or 0o
HEARTBEATS_MAX = 4000000                       # the largest maxHeartbeats of main
RECDEPTH_MAX = 200000                          # the largest maxRecDepth of main
# The fields of the 29 structures whose name has Config in Init/, Std/ and Lean/ of 4.23.0, with the fields they inherit by
# `extends`: Simp.Config 27, Grind.Config 29, DecideConfig 4 (kernel, native, revert, zetaReduce), Rewrite.Config 4, OmegaConfig 4,
# Contradiction.Config 4, ... (160 names). Generated by a script over ~/.elan/toolchains/leanprover--lean4---v4.23.0/src/lean: it
# strips the comments (so a docstring is not read as a field), tracks namespace/section/end to name each structure, reads the
# header up to `where` for `extends` (resolved by namespace), and takes the names of the lines at the indentation of the body
# (`name : T`, `name := v`, `(a b : T)`, several lines per field included), less `mk` and `private`. Checked by hand against
# the source for the five of the self-test. Used by the +x of one letter and by the self-test (which also checks the fields).
CONFIG_FIELDS = set("""
abstractProof acNf allowLeapSeconds allowSynthFailures andFlattening approx arith assignSyntheticOpaque autoUnfold
backtracking beta binaryProofs bitVecOfNat bool caller canonHeartbeats catchRuntime checkTypes clean commitIndependentGoals
config configKey congrConsts constApprox constructor contextual ctxApprox cutsat decide descend discharge dsimp elimLets
ematch embeddedConstraintSubst emptyType enums eq? eta etaPoly etaStruct exfalso exp expr ext extAll extractClosed
failIfUnchanged filter fixedInt foApprox funext gen genDiseq generalize goal graphviz ground harder hint implementedBy
implicitDefEqProofs implicits index inlineDefs inlinePartial instances intro iota isDefEqStuckEx jp kernel key leave
letToHave lift linarith lookahead main matchEqs max maxDepth maxDischargeDepth maxRecInline maxRecInlineIfReduce maxSteps
maxSuggestions mbtc mctx memoize merge minHeartbeats missing name native newGoals nondep occs offsetCnstrs only
onlyGivenNames option postponeValue preserveBinderNames proc proj proofIrrelevance proofs qlia quasiPatternApprox ref revert
ring ringNull ringSteps searchFuel shortCircuit side singlePass smallThreshold splitDisjunctions splitImp splitIndPred
splitIte splitMatch splitMinMax splitNatAbs splitNatSub splits stderr stdin stdout stepLimit stopAtRfl structures suspend
symm synthAssignedInstances target targetOnly timeout trace transparency trimProofs trivial types underBinder
unfoldPartialApp unificationHints univApprox useContext useDecide usedOnly value verbose zeta zetaDelta zetaHave zetaReduce
zetaUnused
""".split())
OPTIONS = {"maxRecDepth", "maxHeartbeats", "linter.constructorNameAsVariable", "hygiene"}
HEADS = set("import namespace section end open variable universe include def abbrev theorem structure class inductive"
            " instance example attribute set_option macro notation infix infixl infixr prefix postfix mutual where"
            " deriving".split())
MIXFIX = set("notation infix infixl infixr prefix postfix macro".split())   # they add tokens, which the scanner cannot know
HEAD = re.compile(r"(?:@\[[^\]]*\][ \t]*|(?:private|protected|noncomputable|partial|nonrec|local|scoped)\b[ \t]*)*")
IMPORT = re.compile(rf"import(?:[ \t]+(?:Law|PtLaw|Gen)(?:\.[A-Za-z_](?:(?![!?]){WORD_REST})*)*)+[ \t]*")
TOKEN = re.compile(rf"\d+|{WORD_FIRST}{WORD_REST}*")
# A number as far as Lean may read it: from a digit on, the characters of a numeric literal of any base (0x, 0b, 0o, _, hex
# digits, . and e+-, and ! and ?, which Lean takes inside a name but not first: 0x1!sorry is 0x1, ! and sorry). Where Lean ends
# the number depends on what is before it (1e5axiom is 1e5 and axiom; p.1e+1e1axiom is p.1, e, +, 1e1 and axiom), so words()
# does not decide it: it reads a word at every position of the run. The valid Lean it refuses is a number glued, without
# spaces, to a name that ends in a banned word: 0xdef, 0x1def, p.1.do_open, p.1.foo_def, 1-a_def, 1..a_def (0xDEF passes;
# main has none).
NUMBER_RUN = re.compile(r"\d[\da-fA-FxXoO_.+!?-]*")
WORD = re.compile(f"{WORD_FIRST}{WORD_REST}*")
# The only blanks of Lean: a tab, a lone \r, \x0c or \xa0 is an error, after which Lean still runs the command.
LEAN_BLANKS = re.compile(r"(?: |\r?\n)*")
GLUE = re.compile(r"[\w'!?]")          # a character that continued the old \w word: an exemption must not touch one
GLUE_RUN = re.compile(r"[\w'!?]*")
# The words that start a command in Lean 4.23.0 (not the # ones, nor the modifiers, nor seal and unseal, which only change
# reducibility): first literal of each `syntax|macro|elab ... : command` of Init/ and Lean/, of each @[builtin_command_parser]
# and of the parsers of Lean/Parser/Command.lean, plus prelude, module and the mixfix words (scratch script over src/lean).
COMMAND_WORDS = set("""
abbrev add_decl_doc attribute aux_def axiom binder_predicate builtin_dsimproc builtin_dsimproc_decl
builtin_grind_propagator builtin_initialize builtin_simproc builtin_simproc_decl builtin_simproc_pattern
class declare_bitwise_int_theorems declare_bitwise_uint_theorems declare_command_config_elab
declare_config_elab declare_int_theorems declare_simp_like_tactic declare_sint_simprocs declare_syntax_cat
declare_uint_simprocs declare_uint_theorems def deriving dsimproc dsimproc_decl elab elab_rules
elab_stx_quot end example export gen_injective_theorems grind_pattern grind_propagator import include
inductive infix infixl infixr init_grind_norm init_quot initialize instance macro macro_rules module mutual
namespace norm_cast_add_elim notation omit opaque open postfix prefix prelude recommended_spelling
register_builtin_option register_error_explanation register_label_attr register_linter_set register_option
register_simp_attr register_tactic_tag reset_grind_attrs run_cmd run_elab run_meta section set_option
set_premise_selector show_panel_widgets simproc simproc_decl simproc_pattern structure syntax
tactic_extension test_extern theorem unif_hint universe variable
""".split())
# sha256 of each notation, infix..., macro declaration of main (the text of mixfix_decls), so a copy passes and anything else
# needs the label decisão-humana. Regenerate: git ls-files -z '*.lean' | xargs -0 python3 tools/ci_check.py --decls
MIXFIX_OK = set("""
0902346d403595f96832781874fd8d08c3633f05eb349a9b811ab521cf3c29e4
1a9a4954d9d3aa94a2d11c8354efc69893ab3e54f15b1e38adcfd0f18ff5e3b2
1e1469ec711c8419833795fe09c391ecca63a58e04704b70b025b9e11c253b53
1fc80822680049849a6ce17b3a82fe40c64f6c37f9092fd0f7327932f0de44f9
201930f777fdc759690bcc774f9f102bd46c98036cbe1be4fc50d26b91d69e09
2a73f91b1c98f5417f170d3d1a4da2974e2295a0632e96ca143dc8b93765c9ed
3c66668ca4fdaa97ed5c6f0106eb9b29f55c4e44ad241ce805fd8e1f82dcd160
3ca6050bc2752b7a0bd3b9912c9c6ed825b01d04a5a1f5fd932576704e71bee7
44f20e118024cc038d55d5b686626f4eea0094690a00da13487a01cc3e981978
49fd6271033c453e027cae20488cfd31090ca66cdeedc556da9c0524ff87f796
54ac34f5958b795bea7de02e277e821a678f95e546e233543a1ec03834e93c17
664f03eb41ac91a30526dbe8ce007c2e7b3175522a27800d976221d4e193dda1
69203ad545101d52ea7801ad9cb2d2990ae2c77e64abd38b5a89dde0acafd0e5
77ce544a6c37793985d7d1117a235e36d9cb53bec09cfb51e168151d0d7c7624
7bd2668116fac61d21071de7e8ad37e6aa2f48a42be4a9c0b2b829dc0e51074e
7fbf8fda262571cd652ccab99a454795ed3aea8a763952d4ed0ace6b4ae6de3b
81ea1980a0d7db55dd895284dbea2a2c638b17cf68c8862b2bf2a5ea4ce91c5a
896882093f5841102176daf3004ee679e4c427a2f4873a2a0e112938e59158bc
8c23ac657f606eedf52436aa00644bf9571ff788c8534c12f6ea598ac291e321
95cb4e50d6b20f4b53cc82bfd02b8cf9af557f6d28b3e9c8f27737bab876a3e2
b3d6a35b985e2115c6a947358856a0f13bd58a35efda4a4cb8b374562d87fe83
ba68cc5700b01478fda2cadcd0ccf605266b2991daa09c7eea0a5a02ffedbb96
c0712d32e1da58825dad7f783bd14553d2ff1f8a2da9f3c2e7d3ebc9029538e8
cd0a330c172195f25decffa3468de3249adcb938b7c7f58a3658aff94430811b
d105362d725de5912cc98ba1ed20a66c9f1d4b440f6591f0184b701c4732e3f0
d7affc3aea155ea0f930773f1961ebbdffb9a59d8ca610bde4df7f34c613b4bc
dec6da47950e8946f0e1e2c7097eab4443bdae0a6af5a20fb0345f19fb628077
fe3b8a051e8d8588a0d26d1a3b7fd316f45bdebc0b28b932bfe640e141d29b6d
""".split())
RISKY_ATOM = re.compile(r"[-/\"'«»#`$\\]")        # in the string of a notation or macro that main does not have: it fails, label or not
# The namespaces of `open` are read against an allow-list too, because `open X` brings the names of X into scope and so
# changes what a word means (`open Nat` would make `succ` and `add` resolve to Nat's). A namespace N passes only if it
# has no component in ALWAYS_FAIL (the namespaces of code that runs), nor `_root_`, nor an atom «x», and (1) its root
# is a project root, or (2) it is in CORE_OK, or (3) the file declares it (namespace, structure, inductive or class N),
# or (4) it comes after a project name in the same open (`open Law Date`); in (3) and (4) the first component of N must
# not be in INIT_PARTS. Lean's `open N` also opens P.N for the current namespace, its prefixes and the open namespaces,
# and P.N is a namespace of Init only if the first component of N is a component of one: so (3) and (4) reject those
# names, whatever sets the current namespace (a `namespace`, the prefix of a declaration name, `class abbrev`...), and
# the checker never reads it. Classical and Mod are inner components only under Lean (Lean.Order.Classical,
# Lean.Grind.ToInt.Mod), a banned word, so (2) cannot reach them. An open that cannot be read fails (unreadable open),
# as does every name outside these four: what follows `(`, hiding, renaming or in is not read. A simple «name» is its
# own text after the lexer (as «IO» is IO for BANNED), so it is checked as the bare name; any other «...» is the atom
# «x», which hides the name, and an open name with it fails. Measured in main, none of them fails.
PROJECT_ROOTS = {"Law", "PtLaw", "Gen"}
ALWAYS_FAIL = set("IO Lean System Lake EIO BaseIO ST Task".split())
CORE_OK = {
    "Classical",    # classical reasoning (Classical.choice, by_cases on any Prop): pure; 5 opens in main
    "Mod",          # the core namespace holds only the pure class method Mod.mod; main's 14 `open Mod in`
}                   # (Law/Militar/EMFAR.lean) open its local `inductive Mod`, which Lean also resolves to the root Mod
# Every component of every namespace that the 403 modules of Init of Lean 4.23.0 register (namespacesExt): 1027 names
# (the 280 roots and the inner ones). Regenerate:
# lean --stdin <<'EOF' | tr ' ' '\n' | sort -u
# import Lean
# open Lean in
# #eval show IO Unit from do
#   initSearchPath (← findSysroot)
#   let env ← importModules #[{module := `Init}] {}
#   let mut parts : NameSet := {}
#   for i in [:env.header.moduleNames.size] do
#     for n in namespacesExt.getModuleEntries env i do
#       for c in n.components do parts := parts.insert c
#   IO.println (" ".intercalate (parts.toList.map toString))
# EOF
INIT_PARTS = set("""
AC Acc AccessRight Add AddCommGroup AddCommMonoid AddRightCancel Alternative And AndOp AndThen Antisymm Append
Applicative ApplyConfig ApplyNewGoals Array Associative Asymm Attach Attr BEq Backtrackable BaseIO Bind BitVec Bool
Bound BoundShape BoundedUpwardEnumerable Buffer ByteArray CCPO CancelToken Category Char CheckGoalType CheckTactic
Child Classical Closed ClosedOpen ClosedOpenIntersection Coe CoeDep CoeFun CoeHTC CoeHTCT CoeHead CoeOTC CoeOut
CoeSort CoeT CoeTC CoeTail Coeffs CommRing CommSemiring Command Commutative Compat Complement CompleteLattice Config
ConfigCtx Constraint Context ContextInformation Conv Cooper DSimp Data Decidable DecideConfig DefaultConsumers
DirEntry Div DivModArgs DivModState DoResultBC DoResultPR DoResultPRBC DoResultSBC Dvd Dynamic EIO EStateM Elab Empty
EmptyCollection Eq EquivBEq Equivalence Error EtaStructMode EvalInformation Example Except ExceptCpsT ExceptT
Exception Exists ExistsAddOfLT Expr ExprCnstr Ext ExtractLetsConfig FS False Field FilePath FileRight FileType
FilterMap Fin Finite FinitenessRelation FlatOrder FlattenAllowability FlattenBehavior Float Float32 FloatArray
FloatSpec ForIn ForIn' ForInStep ForM Format Function Functor GE GT GetElem GetElem? Grind HAdd HAnd HAndThen HAppend
HDiv HEq HMod HMul HOr HOrElse HPow HSMul HShiftLeft HShiftRight HSub HXor Handle HasEquiv HasFiniteRanges HasSSubset
HasSubset Hashable HomogeneousPow HygieneInfo IO ISize Id IdempotentOp Identity Iff ImplicationOrder
InfinitelyUpwardEnumerable Inhabited Insert Int Int16 Int32 Int64 Int8 IntCast IntInterval IntList IntModule Inter
Internal InternalCombinators InternalConsumers Inv InvImage Irrefl IsCharP IsInfix IsLinearOrder IsLinearPreorder
IsOrdered IsPartialOrder IsPlausibleIndirectOutput IsPlausibleIndirectSuccessorOf IsPlausibleNthOutputStep IsPrefix
IsPreorder IsSuffix Iter IterM IterStep Iterator IteratorAccess IteratorCollect IteratorCollectPartial IteratorLoop
IteratorLoopPartial IteratorSize IteratorSizePartial Iterators LE LT Lawful LawfulApplicative LawfulBEq
LawfulClosedOpenIntersection LawfulClosedUpperBound LawfulCommIdentity LawfulDeterministicIterator LawfulFunctor
LawfulGetElem LawfulHashable LawfulIdentity LawfulIteratorCollect LawfulIteratorLoop LawfulIteratorSize
LawfulLeftIdentity LawfulMonad LawfulMonadLift LawfulMonadLiftBindFunction LawfulMonadLiftFunction LawfulMonadLiftT
LawfulOpenUpperBound LawfulOrderInf LawfulOrderLT LawfulOrderMax LawfulOrderMin LawfulOrderSup LawfulRangeSize
LawfulRightIdentity LawfulSingleton LawfulUnboundedUpperBound LawfulUpwardEnumerable LawfulUpwardEnumerableLE
LawfulUpwardEnumerableLT LawfulUpwardEnumerableLeast? LawfulUpwardEnumerableLowerBound
LawfulUpwardEnumerableUpperBound Lean Least? LeftIdentity Lex LiftLetsConfig LiftRel Linarith Linear LinearCombo
LinearOrder LinearlyUpwardEnumerable List Loop LowerBound MProd Macro MacroScopesView Map Max MaxEqOr Mem Membership
MergeSort Meta Metadata Methods Min MinEqOr Mod Mode Module Mon Monad MonadControl MonadControlT MonadEval MonadEvalT
MonadExcept MonadExceptOf MonadFinally MonadFunctor MonadFunctorT MonadLift MonadLiftT MonadNameGenerator
MonadPrettyFormat MonadQuotation MonadReader MonadReaderOf MonadRef MonadShareCommon MonadState MonadStateOf
MonadWithReader MonadWithReaderOf Monadic MonoBind Mul Name NameGenerator Nat NatCast NatModule NatPow Ne NeZero Neg
NoNatZeroDivisors NodeDef Nodup NonNeg NonScalar Nonempty NonemptyType Nonneg NonnegCoeffs NormCastConfig Not NullCert
Object Occurrences OfCommSemiring OfNat OfNatModule OfScientific OfSemiring Omega OmegaConfig One Option OptionT Or
OrElse OrOp Ord Order OrderedAdd OrderedRing Ordering Output PEmpty PLift PNonScalar PProd PRange PSigma PSum PULift
PUnit Pairwise Parser ParserDescr Partial PartialEquivBEq PartialOrder Perm Pi Platform PlausibleIterStep
PlausibleStep Poised Poly PolyCnstr Pos PostconditionT Pow Power Preorder Preresolved PrettyPrinter Prim Priority
Process Prod Productive ProductivenessRelation Promise Pure Q Queue Quot Quote Quotient RArray RProd RandomGen Range
RangeIterator RangeShape RangeSize ReaderT Ref Refl ReflBEq Rel Relation RepeatIterator Repr ReprAtom ReprTuple Result
RevLex ReverseImplicationOrder Rewrite RightIdentity Ring Runtime SDiff SMul SOM ST STWorld SearchPath Self Semiring
Sep SepArray Seq SeqLeft SeqRight Setoid ShareCommon ShareCommonM ShareCommonT ShiftLeft ShiftRight Sigma Simp Simproc
Singleton SizeOf Slice Sliceable SolveByElim SomeLtNone SourceInfo SpawnArgs Squash State StateCpsT StateFactory
StateFactoryBuilder StateFactoryImpl StateRefT' StateT Std StdGen Stdio StdioConfig Step Stepwise Stream String Sub
Subarray SubarrayData Sublist Subrelation Subset Subsingleton Substring Subtype Sum SupportsLowerBound
SupportsUpperBound Syntax System SystemTime TSepArray TSyntax TSyntaxArray Tactic Task TaskState TerminationMeasures
Thunk ToBool ToFormat ToInt ToIterator ToStream ToString Total Trans TransGen TransparencyMode True Try TypeName Types
UInt16 UInt32 UInt64 UInt8 ULift ULiftIterator ULiftT USize Union Unit UpperBound UpwardEnumerable Uri UriEscape Var
Variable Vector WellFounded WellFoundedRelation WithWF XorOp Zero _impl _unary adaptExcept add addConst add_congr
align all allOrNone allow alreadyExists and anonymous any anyM append appendCore atEnd atIdx? atIdxSlow? atom
attachWith attachWith_map attachWith_mem_toArray attach_bind attach_cons attach_push attach_toList below beq binary
bind bindCont binderPred bool branch break bsize byCases cancelAux caseStrongRecOn casesOn cat chain ci closed co
coeff combine combine' combineC compareLex concat cond cons cons_lex_cons const continue conv countP curr' dcond decEq
decNonneg decidableBAll decidableBEx decidableBallLT decidableEq decidableExistsFin decidableExistsLT
decidableExistsLT' decidableExistsMem decidableForallFin decidableForallMem decidableLex default denote denote'
denoteAsIntModule denoteS dir disallow div divSubtractShift done dropLast dvd_solve_elim_cert ediv elim elim0 emod
empty eq eq_gcd_cert eq_or_lt_of_le eraseDupsBy eraseIdx eraseP_eq_eraseIdx eraseP_filterMap eraseRepsBy error eval
evalList exists_prop_decidable extract false fdiv file fill filter filterM filterMap filterMapM filterMapM_cons
filterMapTR filterMap_push filterMap_replicate filterTR finally find?_pmap findFinIdx? findIdx findIdx?
findIdx?_eq_findSome?_zipIdx findSome? findSomeM? finished firstDiffPos flatMapM flatten fmod fold_eq_finRange_foldl
foldl foldlM foldlMUnsafe foldlM_attachWith foldlM_filterMap foldlM_toList foldlM_unattach foldlRecOn foldl_filterMap
foldl_filterMap' foldrM foldrM_eq_reverse_foldlM_toList foldrRecOn forIn forIn' forIn'_cons forIn'_eq_foldlM
forIn'_eq_match forIn'_eq_match_step forIn'_toList forInUnsafe forM forward gcd gcdCoeffs get get! get' get?
get?Internal getD getElem?_zipWith getElem?_zipWithAll getElem_cons getElem_sdiv getElem_zero_flatten getImpl getLast
getLast! getLast? getLastD getLeft getM getRight getRight? go go₁ go₂ group gt hardwareFault hasDecEq hasQuote hash
head head?_dropWhile_not ident ii illegalOperation imp inappropriateType induction inductionOn inherit inl inr insert
insertC instDecidableAnd instDecidableEq instDecidableEqChar instDecidableEqFin instDecidableEqOfIff
instDecidableEqOfLawfulBEq instDecidableEqPos instDecidableEqProd instDecidableExistsOfDecidablePred
instDecidableForallBitVec instDecidableForallBitVecZero instDecidableForallOfDecidablePred
instDecidableForallVectorZero instDecidableLiftRel instDecidableOr instDecidablePairwise instDecidableRelLt
instDecidableRelOfDecidableEq instDecidableRelSumLex instForIn'InferInstanceMembership instHashableBool
instHashableInt instHashableOption instHashablePEmpty instHashableProd instIterator instIteratorAccess
instIteratorLoop instIteratorLoopPartial instIteratorSizeRangeIteratorIdOfRangeSize instLEQOfOrderedAdd
instMonadLiftSTEST instMonadStateOf instNeZeroNatHAdd instNeZeroNatHAdd_1 instNeZeroNatHMul instNonemptyOfMonad
instOrdBool instOrdOption instQuoteBoolMkStr1 instQuoteProdMkStr1 instReprEmpty instReprExcept instReprIterator
instReprResult instReprStdGen instStreamIterOfProductiveOfIteratorAccessId instStreamList instStreamProd
instSubsingletonDecidable instSubsingletonPLift instSubsingletonProd instSubsingletonULift instToFormatProd
instToString instToStringDecidable instToStringExcept instToStringInt instToStringOption instToStringProd
instToStringResult instToStringSigma instToStringSum instances intCast intMul interrupted intersperseTR
invalidArgument io isEqSome isEqv isFalse isImpossible isLE isLT isLeft isNum? isPrefixOf isSome isSorted isSublist
isTrue isUnsatDiseq isUnsatEq isZero iterates iunfoldr le le_of_le_cert leadCoeff leaf length lengthTRAux lex line
lookup loop loop_eq lt map mapFinIdx mapFinIdxM mapFinIdx_eq_cons_iff' mapFinIdx_eq_zipIdx_map mapIdx mapIdxM
mapIdx_eq_zipIdx_map mapM mapM' mapTR map_unattach mem merge mergeIdem min missing mk mod modCore modifyGet
modifyTailIdx modn mul mulC mulConst mulConstC mulL mulMon mulMonC mulR mulRec mul_congr mult natCast natMul neg
negOfNat negSucc nest nil noConfusionType noFileOrDirectory noSuchThing node nodeWithAntiquot nonDependentFirst
nonDependentOnly nonReservedSymbol none norm normalize? notClasses npow npowRec null num ofBitVec ofBoolListBE
ofExcept ofFin ofNat of_findIdx?_eq_some ok op open or orElse original other otherError parser partition pbind pelim
permissionDenied pfilter piped pmap pmap_or pos pow prev propDecidable protocolError pure pureReturn push r range
range' range'TR rawStx rcasesPat read readWrite reducible rel remainingBytes removeNeutrals repeat replace replicate
replicateTR resourceBusy resourceExhausted resourceVanished return reverse reverseAux reverse_attach revlexWF
rintroPat run_bind running sdiv sdiv_eq sepBy sepBy1 sequence set set! shiftLeft shiftRight sign size sizeOf skip some
sort span splitAt splitBy step_filterM step_filterMap step_filterMapM step_filterMapWithPostcondition
step_filterWithPostcondition str sub succ successor swap symbol symlink synthetic tag tail_attach take tdiv text then
tidy? timeExpired toArrayMapped toArrayMappedPartial toArrayMapped_eq_match_step toArray_eq_match_step toBitVec toBool
toByteArray toExpr toFin toHandleType toInt toList toListLitAux toListRev toList_eq_match toNat toPoly toPoly' toPolyC
trailingNode true tryCatch tryFinally uget unary unbounded unexpectedEof unit unsatisfiedConstraints
unsupportedOperation unsupportedSyntax unzip unzipTR up userError uset utf8ByteSize value var vector₂_induction
vector₃_induction version waiting write writeNew yield zero zipIdx zipIdx_succ zipWith zipWithAll zipWithM zipWithM'
""".split())
# The lexer reads a simple «in», «hiding», «renaming» or «scoped» as the bare word, which the open reader would take for
# the keyword of open and stop (or skip) there: so these four are forbidden in «» anywhere, even in a comment or string.
OPEN_KEYWORD = re.compile(r"«(in|hiding|renaming|scoped)»")
OPEN_STOP = {"in", "hiding", "renaming"}
OPEN_END = re.compile(r"\n\S")                           # a command goes on only in indented lines
OPEN_NAME = re.compile(rf"\s*({IDENT})")
DECLARED = re.compile(rf"\s+(?:(?:inductive|abbrev)\s+)?({IDENT})")   # after namespace, structure, inductive, class


def glued(text, s, e):
    """Whether the word text[s:e] touches a [\\w'!?]: the old \\w word and Lean's word then disagree on it, so it exempts nothing."""
    return bool(GLUE.match(text, e) or s and GLUE.match(text, s - 1))


def words(text):
    """The words of text, by position, each once: the matches of TOKEN and, in a NUMBER_RUN, the word that starts at each
    position after the first digit and right after the run. So wherever Lean ends the number, the word it reads next is here."""
    seen, end = {}, 0
    for t in TOKEN.finditer(text):
        seen[t.span()] = t
        if t.start() >= end and (run := NUMBER_RUN.match(text, t.start())):
            end = run.end()
            for m in (WORD.match(text, k) for k in range(t.start() + 1, end + 1)):
                if m:
                    seen.setdefault(m.span(), m)
    return [seen[k] for k in sorted(seen)]


def command_heads(text):
    """(start of the line, start of the word, word) of each command head: a line at column 0, after attributes and
    modifiers. Blank lines, closing brackets and termination_by or decreasing_by continue the declaration before."""
    for m in re.finditer(r"^\S", text, re.M):
        e = HEAD.match(text, m.start()).end()
        c, t = text[e:e + 1], TOKEN.match(text, e)
        w = t.group() + GLUE_RUN.match(text, t.end()).group() if t else c
        if not (c.isspace() or not c or c in "])}⟩|" or w in ("termination_by", "decreasing_by")):
            yield m.start(), e, w


def mixfix_decls(src):
    """[(first line, text)] of each notation, infix, infixl, infixr, prefix, postfix and macro declaration of src. The text
    is the raw lines (no comment or string erased, trailing blanks off) from the head to the line before the next head,
    without the blank ones at the end: with the strings erased, "q--" and "Dia" would look the same. Raises Unreadable."""
    text = strip_comments(src)
    raw, clean = src.split("\n"), text.split("\n")
    heads = [(text.count("\n", 0, st), w) for st, _, w in command_heads(text)]
    out = []
    for k, (s, w) in enumerate(heads):
        if w in MIXFIX:
            t = heads[k + 1][0] if k + 1 < len(heads) else len(clean)
            while t > s + 1 and not clean[t - 1].strip():
                t -= 1
            lines = [l.rstrip() for l in raw[s:t]]
            out.append((lines[0].strip(), "\n".join(lines)))
    return out


def new_mixfix(src):
    """[(first line, text)] of the notation and macro declarations of src that main does not have (MIXFIX_OK)."""
    return [(first, body) for first, body in mixfix_decls(src) if hashlib.sha256(body.encode()).hexdigest() not in MIXFIX_OK]


def new_decls(src):
    """The notation and macro declarations of src that main does not have (MIXFIX_OK): they need the label decisão-humana.
    An occurrence that is not at the head of a command, or with a risky string, is a finding of forbidden_lean, label or not."""
    try:
        return [first for first, _ in new_mixfix(src)]
    except Unreadable:
        return []                                       # forbidden_lean reports it


def attribute_findings(text):
    """R9: every attribute of @[...] and attribute [...] is in ATTRIBUTES, after local/scoped/-; a nested [ is not read."""
    found = []
    for m in re.finditer(rf"(?:@|(?<!(?=\w){WORD_REST})attribute\s*)\[([^\]]*)\]", text):
        if "[" in m.group(1):
            found.append("attribute not allowed: nested [")
        for part in m.group(1).split(","):
            name = (re.match(r"(?:(?:local|scoped)\s+|-)?\s*(\S*)", part.strip()).group(1))
            if name not in ATTRIBUTES:
                found.append(f"attribute not allowed: {name}")
    return found


def config_findings(text):
    """The config items of tactics, read wherever they are (not from the name of a tactic): `(x := v)` with x outside NAMED_ARGS,
    splits (a decimal) and disch (omega), and `+x` with x outside PLUS_OPTIONS (or the b and i of a sum after an operand).
    text is without comments and the content of strings."""
    found = set()
    for m in NAMED_ARG.finditer(text):
        name, rest = "".join(m.group(1).split()), text[m.end():]
        if name == "splits":
            ok = SPLITS.match(rest)
        elif name == "disch":
            ok = DISCH.match(rest)
        else:
            ok = name in NAMED_ARGS or name == "have"       # `(have := h; t)`: the keyword, a tactic in parentheses (never «have»)
        if not ok:
            found.add(f"named argument or tactic config not allowed: ({name} := ...)")
    for m in SIGN_PLUS.finditer(text):
        name, before = "".join((m.group(1) or "«x»").split()), text[m.start() - 1:m.start()]
        if name in PLUS_OPTIONS or before and OPERAND.match(before) and name in SUM_NAMES and name not in CONFIG_FIELDS:
            continue
        found.add(f"glued +{name} is read as a tactic option and is not allowed (only +kernel, +revert); "
                  f'for a sum write it with spaces, e.g. "a + {name}"')
    return found


def declared_names(text):
    """The names, as written, of the namespaces, structures, inductives and classes that the file declares."""
    found = set()
    for _, e, w in command_heads(text):
        m = DECLARED.match(text, e + len(w)) if w in ("namespace", "structure", "inductive", "class") else None
        if m:
            found.add("".join(m.group(1).split()))
    return found


def open_names(text, start):
    """The namespaces of the open command whose `open` ends at start: the identifiers up to `(`, in, hiding, renaming or
    the end of the command, after an optional `scoped`. None if there is none or something else follows them."""
    end = OPEN_END.search(text, start)
    seg, pos, names, first, stopped = text[:end.start() if end else len(text)], start, [], True, False
    while (m := OPEN_NAME.match(seg, pos)):
        name = "".join(m.group(1).split())
        if name in OPEN_STOP:
            stopped = True
            break
        if not (first and name == "scoped"):
            names.append(name)
        first, pos = False, m.end()
    return names if names and (stopped or seg[pos:].lstrip()[:1] in ("", "(")) else None


def open_ok(name, before, declared):
    """Whether the namespace name may be opened after the names `before` in the same open (the four conditions)."""
    parts = name.split(".")
    if ALWAYS_FAIL & set(parts) or "_root_" in parts or "«" in name:
        return False
    if parts[0] in PROJECT_ROOTS or name in CORE_OK:
        return True
    return parts[0] not in INIT_PARTS and (
        name in declared or any(b.split(".")[0] in PROJECT_ROOTS for b in before))


def open_findings(text):
    """The allow-list of the namespaces of `open`: every `open` that words() sees is checked, also after a `.` (Lean reads
    1.open as 1. and open). text is without comments and the content of strings."""
    found, declared = set(), declared_names(text)
    for t in words(text):
        if t.group() != "open":
            continue
        names = open_names(text, t.end())
        if names is None:
            found.add(f"unreadable open at line {text.count(chr(10), 0, t.start()) + 1}")
        found |= {f"open outside the allowed namespaces: {n}" for k, n in enumerate(names or [])
                  if not open_ok(n, names[:k], declared)}
    return found


def command_findings(text):
    """R9: the allow-list of commands. A line at column 0 starts an allowed command (after attributes and modifiers) or
    continues one; a word of COMMAND_WORDS is accepted only at such a head, except end, deriving instance (with only spaces and line breaks between them) and the
    `open ... in` and `set_option ... in` of a term; imports are Law, PtLaw and Gen; # and a letter, a set_option
    outside OPTIONS, a maxHeartbeats or maxRecDepth that is not a decimal or is above the largest of main, a config item
    outside the allow-lists (config_findings), the tactic `sleep <num>` and the words of BANNED are not. text is already without comments and the content of strings."""
    found, heads = set(), set()
    for start, e, w in command_heads(text):
        if w not in HEADS:
            found.add(f"command not allowed at line {text.count(chr(10), 0, e) + 1}: {w}")
        elif w == "import" and not IMPORT.fullmatch(text[start:].split("\n", 1)[0].rstrip()):
            found.add("import outside Law, PtLaw and Gen")
        heads.add(e)
    prev, last = "", 0
    for t in words(text):
        w = t.group()
        if w in BANNED or w.startswith(("dbg", "include_")):
            found.add(w)
        elif w == "sleep" and SLEEP_NUM.match(text, t.end()):
            found.add("sleep <num>")
        elif w in COMMAND_WORDS and t.start() not in heads and not (
                w in ("end", "deriving") or w == "instance" and prev == "deriving" and LEAN_BLANKS.fullmatch(text, last, t.start())
                or w in ("open", "set_option") and any(
                    m.group() == "in" and not glued(text, m.start(), m.end())
                    for m in TOKEN.finditer(text, t.end(), text.find("\n", t.end()) % (len(text) + 1)))):
            found.add(f"{w} outside the head of a command")
        prev = "" if glued(text, t.start(), t.end()) else w
        last = t.end()
    found |= {"set_option " + m.group(1) for m in re.finditer(r"set_option\s+(\S+)", text) if m.group(1) not in OPTIONS}
    found |= {m.group(0) for m in FORBIDDEN.finditer(text)}
    found |= {f"set_option {m.group(1)} {m.group(2)}" for m in re.finditer(r"set_option\s+(maxHeartbeats|maxRecDepth)\s+(\S*)", text)
              if not INTEGER.fullmatch(m.group(2)) or int(m.group(2)) > (HEARTBEATS_MAX if m.group(1) == "maxHeartbeats" else RECDEPTH_MAX)}
    found |= config_findings(text)
    found |= open_findings(text)
    return found | ({"# command"} if re.search(r"#[A-Za-z_]", text) else set())


def forbidden_lean(src):
    """The forbidden constructs found in Lean source outside comments (R9); one finding if it cannot be read."""
    try:
        text, decls = strip_comments(src), new_mixfix(src)
    except Unreadable as e:
        return [f"unreadable Lean source ({e})"]
    risky = {f"notation or macro with a string Lean may read as a comment or part of a token: {first[:40]}" for first, body in decls
             if any(RISKY_ATOM.search(a) for a in re.findall(r'"((?:[^"\\]|\\.)*)"', body))}
    keywords = {f"keyword of open written as «{m.group(1)}»: not allowed" for m in OPEN_KEYWORD.finditer(src)}
    return sorted(command_findings(text) | set(attribute_findings(text)) | risky | keywords)
