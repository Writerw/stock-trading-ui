/// A bundled list of common NSE instruments so the search/auto-select works
/// even on web or offline. On the installed app, NSE's live autocomplete is
/// merged on top of this. Not exhaustive — just a practical starter set.

class Instrument {
  final String symbol;
  final String name;
  final String segment; // 'EQ' or 'INDEX'
  const Instrument(this.symbol, this.name, {this.segment = 'EQ'});
  String get exchange => 'NSE';
}

const List<Instrument> kInstruments = [
  Instrument('NIFTY', 'Nifty 50', segment: 'INDEX'),
  Instrument('BANKNIFTY', 'Nifty Bank', segment: 'INDEX'),
  Instrument('FINNIFTY', 'Nifty Fin Services', segment: 'INDEX'),
  Instrument('RELIANCE', 'Reliance Industries'),
  Instrument('TCS', 'Tata Consultancy Services'),
  Instrument('HDFCBANK', 'HDFC Bank'),
  Instrument('ICICIBANK', 'ICICI Bank'),
  Instrument('INFY', 'Infosys'),
  Instrument('SBIN', 'State Bank of India'),
  Instrument('BHARTIARTL', 'Bharti Airtel'),
  Instrument('ITC', 'ITC'),
  Instrument('LT', 'Larsen & Toubro'),
  Instrument('AXISBANK', 'Axis Bank'),
  Instrument('KOTAKBANK', 'Kotak Mahindra Bank'),
  Instrument('HINDUNILVR', 'Hindustan Unilever'),
  Instrument('BAJFINANCE', 'Bajaj Finance'),
  Instrument('MARUTI', 'Maruti Suzuki'),
  Instrument('ASIANPAINT', 'Asian Paints'),
  Instrument('HCLTECH', 'HCL Technologies'),
  Instrument('WIPRO', 'Wipro'),
  Instrument('TATAMOTORS', 'Tata Motors'),
  Instrument('TATASTEEL', 'Tata Steel'),
  Instrument('SUNPHARMA', 'Sun Pharma'),
  Instrument('TITAN', 'Titan Company'),
  Instrument('ULTRACEMCO', 'UltraTech Cement'),
  Instrument('NESTLEIND', 'Nestle India'),
  Instrument('POWERGRID', 'Power Grid'),
  Instrument('NTPC', 'NTPC'),
  Instrument('ONGC', 'ONGC'),
  Instrument('COALINDIA', 'Coal India'),
  Instrument('ADANIENT', 'Adani Enterprises'),
  Instrument('ADANIPORTS', 'Adani Ports'),
  Instrument('JSWSTEEL', 'JSW Steel'),
  Instrument('GRASIM', 'Grasim Industries'),
  Instrument('HINDALCO', 'Hindalco'),
  Instrument('DRREDDY', "Dr Reddy's Labs"),
  Instrument('CIPLA', 'Cipla'),
  Instrument('DIVISLAB', "Divi's Labs"),
  Instrument('BAJAJFINSV', 'Bajaj Finserv'),
  Instrument('TECHM', 'Tech Mahindra'),
  Instrument('INDUSINDBK', 'IndusInd Bank'),
  Instrument('EICHERMOT', 'Eicher Motors'),
  Instrument('HEROMOTOCO', 'Hero MotoCorp'),
  Instrument('BAJAJ-AUTO', 'Bajaj Auto'),
  Instrument('BRITANNIA', 'Britannia'),
  Instrument('APOLLOHOSP', 'Apollo Hospitals'),
  Instrument('BPCL', 'BPCL'),
  Instrument('TATACONSUM', 'Tata Consumer'),
  Instrument('SBILIFE', 'SBI Life'),
  Instrument('HDFCLIFE', 'HDFC Life'),
  Instrument('IDFCFIRSTB', 'IDFC First Bank'),
  Instrument('IDEA', 'Vodafone Idea'),
  Instrument('YESBANK', 'Yes Bank'),
  Instrument('PNB', 'Punjab National Bank'),
  Instrument('BANKBARODA', 'Bank of Baroda'),
  Instrument('GAIL', 'GAIL India'),
  Instrument('BHEL', 'BHEL'),
  Instrument('ALEMBICLTD', 'Alembic'),
  Instrument('VEDL', 'Vedanta'),
  Instrument('ZOMATO', 'Zomato'),
  Instrument('PAYTM', 'One97 (Paytm)'),
  Instrument('DMART', 'Avenue Supermarts'),
  Instrument('IRCTC', 'IRCTC'),
  Instrument('DLF', 'DLF'),
  Instrument('LICI', 'LIC of India'),
];

/// Local fuzzy filter over the bundled list.
List<Instrument> searchLocal(String q) {
  final s = q.trim().toUpperCase();
  if (s.isEmpty) return kInstruments.take(20).toList();
  final out = kInstruments
      .where((i) => i.symbol.contains(s) || i.name.toUpperCase().contains(s))
      .toList();
  // exact/prefix first
  out.sort((a, b) {
    final ap = a.symbol.startsWith(s) ? 0 : 1;
    final bp = b.symbol.startsWith(s) ? 0 : 1;
    return ap.compareTo(bp);
  });
  return out.take(30).toList();
}

/// A curated starter set for "auto-load popular".
const List<String> kPopular = [
  'RELIANCE', 'TCS', 'HDFCBANK', 'INFY', 'ICICIBANK',
  'SBIN', 'ITC', 'TATAMOTORS', 'AXISBANK', 'BHARTIARTL',
];
