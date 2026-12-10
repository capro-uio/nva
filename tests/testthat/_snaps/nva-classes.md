# print.nva_person / prints person details

    Code
      print(person)
    Message
      
      -- Kjetil Telle ----------------------------------------------------------------
      Cristin ID: 1234
      
      -- Active affiliations --
      
      * Researcher at 185.90.0.0

# print.nva_person / handles person with no active affiliations

    Code
      print(person)
    Message
      
      -- Test Person -----------------------------------------------------------------
      Cristin ID: 999

# print.nva_person / handles person with no affiliations

    Code
      print(person)
    Message
      
      -- No Affils -------------------------------------------------------------------
      Cristin ID: 000

# print.nva_organization / prints organization details

    Code
      print(org)
    Message
      
      -- University of Oslo ----------------------------------------------------------
      Acronym: UIO
      Cristin ID: 185.90.0.0
      Country: NO
      3 sub-units

# print.nva_organization / falls back to nb label when en is missing

    Code
      print(org)
    Message
      
      -- Norsk Org -------------------------------------------------------------------
      Cristin ID: 1.0.0.0

# print.nva_organization / handles missing optional fields

    Code
      print(org)
    Message
      
      -- Unknown ---------------------------------------------------------------------
      Cristin ID: 1.0.0.0

# print.nva_publication / prints publication details

    Code
      print(pub)
    Message
      
      -- A Great Paper ---------------------------------------------------------------
      ID: abc-123
      Year: 2024
      Type: AcademicArticle
      Status: PUBLISHED
      Contributors: Alice Smith, Bob Jones

# print.nva_publication / truncates long contributor lists

    Code
      print(pub)
    Message
      
      -- Many Authors ----------------------------------------------------------------
      ID: x
      Year: 2025
      Type: AcademicArticle
      Contributors: Author 1, Author 2, Author 3, Author 4, Author 5, ... and 3 more

# print.nva_publication / handles missing optional fields

    Code
      print(pub)
    Message
      
      -- Untitled --------------------------------------------------------------------
      ID: minimal

