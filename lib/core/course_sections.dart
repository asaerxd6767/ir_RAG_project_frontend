import 'package:material_ui/material_ui.dart';

enum CourseSectionId {
  dataAcquisition,
  preprocessing,
  stemming,
  invertedIndex,
  tfidf,
  rag,
}

class CourseSectionLink {
  const CourseSectionLink({
    required this.label,
    required this.description,
    required this.icon,
    required this.tabIndex,
  });

  final String label;
  final String description;
  final IconData icon;
  final int tabIndex;
}

class CourseSection {
  const CourseSection({
    required this.id,
    required this.lectureTag,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.overview,
    required this.whyItMatters,
    required this.mechanics,
    required this.exampleTitle,
    required this.example,
    required this.appFlow,
    required this.appLink,
  });

  final CourseSectionId id;
  final String lectureTag;
  final String title;
  final String subtitle;
  final IconData icon;
  final String overview;
  final String whyItMatters;
  final List<String> mechanics;
  final String exampleTitle;
  final String example;
  final String appFlow;
  final CourseSectionLink appLink;
}

class CourseSections {
  const CourseSections._();

  static const List<CourseSection> all = <CourseSection>[
    CourseSection(
      id: CourseSectionId.dataAcquisition,
      lectureTag: 'Section 1',
      title: 'Data Acquisition & Crawling',
      subtitle: 'Collect and extract documents',
      icon: Icons.travel_explore_rounded,
      overview: 'Data acquisition is the first step in an IR/RAG pipeline: collecting raw documents from sources such as text files, PDFs, DOCX files, or web pages. Crawling follows links to discover pages, then extraction converts them into clean text that downstream stages can process.',
      whyItMatters: 'Retrieval quality is bounded by corpus quality. If relevant documents are missing, noisy, or poorly extracted, later indexing and generation stages cannot recover the lost information.',
      mechanics: <String>[
        'Document readers handle formats differently: plain text is read directly, PDF/DOCX require parsers, and web pages require HTML fetching and extraction.',
        'A crawler requests pages, parses HTML, extracts meaningful content (e.g., paragraph text), and can follow discovered links while respecting limits.',
        'Metadata such as source URL, title, and document IDs should be preserved for provenance and citation.',
        'Extracted text is stored as the corpus input for preprocessing and indexing.',
      ],
      exampleTitle: 'Web crawl extraction example',
      example:
          'Source: https://example.edu/ir\n'
          'HTTP GET -> 200 OK\n'
          'HTML <p>Information retrieval finds relevant documents...</p>\n'
          'Extracted text: "Information retrieval finds relevant documents..."\n'
          'Stored as: document {id: doc_12, url, title, content}',
      appFlow: 'In this app, the Corpus tab submits URLs to the backend ingestion pipeline. The backend crawls/extracts content, then preprocesses and indexes it. The ingestion dialog shows real job stages from queued to ready.',
      appLink: CourseSectionLink(
        label: 'Open Corpus',
        description: 'Add URLs and watch ingestion progress',
        icon: Icons.library_books_rounded,
        tabIndex: 1,
      ),
    ),
    CourseSection(
      id: CourseSectionId.preprocessing,
      lectureTag: 'Section 2',
      title: 'Preprocessing',
      subtitle: 'Tokenize, normalize, remove noise',
      icon: Icons.cleaning_services_rounded,
      overview: 'Preprocessing transforms raw text into normalized tokens that can be indexed and compared reliably. Common steps include tokenization, case folding/normalization, punctuation handling, and stop-word removal.',
      whyItMatters: 'Users and documents rarely use identical surface forms. Preprocessing reduces accidental variation so retrieval matches meaning-bearing terms rather than formatting noise.',
      mechanics: <String>[
        'Tokenization splits text into units (tokens/words), e.g., using whitespace or NLP tokenizers.',
        'Normalization lowercases text and handles punctuation/symbols to reduce superficial differences.',
        'Stop-word removal drops high-frequency low-information words like "is", "an", and "to" when appropriate.',
        'The output is a cleaned token stream used by stemming, indexing, or vectorization.',
      ],
      exampleTitle: 'Tokenization and stop-word removal',
      example:
          'Input: "Python is an easy to learn, powerful programming language."\n'
          'Tokens: [python, is, an, easy, to, learn, powerful, programming, language]\n'
          'Stop words removed: [python, easy, learn, powerful, programming, language]\n'
          'Effect: query "easy python programming" can match the document.',
      appFlow: 'The Dataflow tab visualizes this stage with live before/after examples. During corpus ingestion, backend preprocessing prepares chunks before they are indexed for retrieval.',
      appLink: CourseSectionLink(
        label: 'Open Dataflow',
        description: 'Inspect preprocessing before/after',
        icon: Icons.account_tree_rounded,
        tabIndex: 2,
      ),
    ),
    CourseSection(
      id: CourseSectionId.stemming,
      lectureTag: 'Section 3',
      title: 'Stemming & Lemmatization',
      subtitle: 'Normalize word forms',
      icon: Icons.text_fields_rounded,
      overview: 'Stemming and lemmatization reduce different word forms to a common representation. Stemming usually chops suffixes heuristically (Porter/Snowball), while lemmatization uses linguistic rules to produce a dictionary lemma.',
      whyItMatters: 'A query containing "running" should often match documents containing "run" or "runs". Morphological normalization improves recall without requiring exact word-form matches.',
      mechanics: <String>[
        'Porter/Snowball stemmers apply rule-based suffix stripping: running/run/runner -> run/runn depending on rules.',
        'Lemmatization maps words to canonical forms using vocabulary and part-of-speech context (better linguistic accuracy, more cost).',
        'Over-stemming can merge unrelated words; under-stemming can miss related forms. The choice is an IR tradeoff.',
        'Normalized terms are used in indexing and query processing so both sides speak the same form.',
      ],
      exampleTitle: 'Porter vs. Snowball stemming',
      example:
          'Words: [run, runner, running, ran, runs, easily, fairly]\n'
          'Porter:  [run, runner, run, ran, run, easili, fairli]\n'
          'Snowball:[run, runner, run, ran, run, easili, fair]\n'
          'Query "running python programs" can match "run python program".',
      appFlow: 'The Dataflow tab includes a stemming/lemmatization stage showing how filtered tokens become normalized terms before TF-IDF/vector storage.',
      appLink: CourseSectionLink(
        label: 'Open Dataflow',
        description: 'See stemming normalization stage',
        icon: Icons.account_tree_rounded,
        tabIndex: 2,
      ),
    ),
    CourseSection(
      id: CourseSectionId.invertedIndex,
      lectureTag: 'Sections 4-5',
      title: 'Inverted Index & Boolean Retrieval',
      subtitle: 'Map terms to postings lists',
      icon: Icons.list_alt_rounded,
      overview: 'An inverted index maps each term in the vocabulary to a postings list of documents (and often positions/frequencies) containing that term. It is the core data structure behind fast keyword retrieval.',
      whyItMatters: 'Scanning every document for every query is too slow. An inverted index enables efficient lookup of candidate documents and supports Boolean operations like AND/OR.',
      mechanics: <String>[
        'Vocabulary/term dictionary: the set of unique indexed terms.',
        'Postings list: for each term, IDs of documents/chunks containing it; may include term frequency or positions.',
        'Term-document incidence matrix is a conceptual view; inverted index is the practical sparse representation.',
        'Boolean retrieval combines postings: AND intersects lists, OR unions lists, NOT excludes.',
      ],
      exampleTitle: 'Term to postings list',
      example:
          'Docs: d1="Glider II is a great soccer ball", d2="What a bad soccer ball", d3="I am happy with The glider"\n'
          'Vocabulary: {glider, soccer, ball, great, bad, happy...}\n'
          'Postings:\n'
          '  glider -> [d1, d3]\n'
          '  soccer -> [d1, d2]\n'
          'Query: glider AND soccer -> intersect([d1,d3],[d1,d2]) = [d1]',
      appFlow: 'This app\'s backend stores an index for chunk retrieval. The Dataflow tab shows the transition from processed terms to searchable TF-IDF/index storage, and Evaluation shows retrieval behavior.',
      appLink: CourseSectionLink(
        label: 'Open Dataflow',
        description: 'View index/vector storage stage',
        icon: Icons.account_tree_rounded,
        tabIndex: 2,
      ),
    ),
    CourseSection(
      id: CourseSectionId.tfidf,
      lectureTag: 'Sections 6-7',
      title: 'TF-IDF & Cosine Ranking',
      subtitle: 'Score and rank relevant chunks',
      icon: Icons.calculate_outlined,
      overview: 'TF-IDF weights terms by how important they are in a document relative to the whole corpus: term frequency measures local importance, inverse document frequency downweights common terms. Cosine similarity ranks documents by vector angle/dot product against a query vector.',
      whyItMatters: 'Not all matching documents are equally relevant. Ranked retrieval orders candidates so the most useful evidence is passed to the user or to a RAG generator.',
      mechanics: <String>[
        'TF (term frequency): how often a term appears in a document/chunk; often normalized.',
        'IDF (inverse document frequency): log(N/df), where df is number of documents containing the term; rare terms get higher weight.',
        'TF-IDF vector: weight[t] = TF(t,d) * IDF(t). Query and documents become vectors in the same term space.',
        'Cosine similarity: cos(q,d) = (q·d) / (||q|| ||d||), ranking chunks by directional similarity.',
      ],
      exampleTitle: 'TF-IDF weighting intuition',
      example:
          'doc1: "The car is driven on the road"\n'
          'doc2: "The truck is driven on the highway"\n'
          'Common terms like "the", "is", "driven", "on" get lower IDF.\n'
          'Distinctive terms like "car/road/truck/highway" get higher IDF.\n'
          'Query: "car road" -> doc1 ranks above doc2 by cosine similarity.',
      appFlow: 'The backend ranks chunks using TF-IDF/cosine-style retrieval. Ask responses include source scores; the Evaluation tab and ranking insight card expose retrieval quality and ranking behavior.',
      appLink: CourseSectionLink(
        label: 'Open Evaluation',
        description: 'See retrieval/ranking metrics',
        icon: Icons.analytics_rounded,
        tabIndex: 3,
      ),
    ),
    CourseSection(
      id: CourseSectionId.rag,
      lectureTag: 'RAG Pipeline',
      title: 'RAG Generation & Grounding',
      subtitle: 'Retrieve, augment, generate',
      icon: Icons.auto_awesome_rounded,
      overview: 'Retrieval-Augmented Generation (RAG) combines information retrieval with language model generation. The system retrieves relevant corpus chunks, assembles them as context, and asks the LLM to answer grounded in that evidence.',
      whyItMatters: 'LLMs can hallucinate or lack course-specific/private knowledge. RAG improves factual grounding by constraining answers to retrieved sources and enabling citations/refusal when evidence is insufficient.',
      mechanics: <String>[
        'Query processing: receive user question and create query representation/terms.',
        'Retrieval: find top-k relevant chunks using vector similarity/ranking.',
        'Context assembly: select and format evidence with source metadata.',
        'Generation & grounding: LLM synthesizes answer from context; if evidence is insufficient, the system should refuse or indicate uncertainty.',
      ],
      exampleTitle: 'Grounded RAG answer flow',
      example:
          'Question: "What is Python?"\n'
          'Retrieve: top chunks from Python tutorial corpus (scores 0.82, 0.76...)\n'
          'Context: [chunk c001] "Python is an easy to learn..." [source: docs.python.org]\n'
          'Generate: grounded answer citing retrieved chunks.\n'
          'If no relevant chunks: return refusal instead of hallucinating.',
      appFlow: 'The Ask tab runs the live RAG flow. The new query pipeline dialog visualizes query receipt, retrieval, context assembly, LLM synthesis, and answer-ready handoff; answer cards show sources.',
      appLink: CourseSectionLink(
        label: 'Open Ask',
        description: 'Try the live RAG query pipeline',
        icon: Icons.question_answer_rounded,
        tabIndex: 0,
      ),
    ),
  ];

  static CourseSection byId(CourseSectionId id) =>
      all.firstWhere((s) => s.id == id);
}
