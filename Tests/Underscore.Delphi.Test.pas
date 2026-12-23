unit Underscore.Delphi.Test;

interface

uses
  DUnitX.TestFramework;

type
  [TestFixture]
  TUnderscoreDelphiTest = class
  public
    [Test]
    procedure MapEmptyList;

    [Test]
    procedure MapEmptySpringList;

    [Test]
    procedure Where;

    [Test]
    procedure Filter;

    [Test]
    procedure MapIntToStringList;

    [Test]
    procedure CastMap;

    [Test]
    procedure MapIntEnumerable;

    [Test]
    procedure MapPInt;

    [Test]
    procedure ReduceEmptyList;

    [Test]
    procedure ReduceIntList;

    [Test]
    procedure ReduceIntListToString;

    [Test]
    procedure ReduceIntDictionary;

    [Test]
    procedure Zip;

    [Test]
    procedure Test123;

    [Test]
    procedure Find;

    [Test]
    procedure FindNothing;

    [Test]
    procedure FindOrDefault;

    [Test]
    procedure Join;

    [Test]
    procedure IntersectionEmpty;

    [Test]
    procedure Intersection;

    [Test]
    procedure Difference;

    [Test]
    procedure Union;

    [Test]
    procedure EveryFalse;

    [Test]
    procedure EveryTrue;

    [Test]
    procedure EveryFalseTList;

    [Test]
    procedure Min;

    [Test]
    procedure Max;

    [Test]
    procedure Uniq;

    [Test]
    procedure MapDictionary;

    [Test]
    procedure MapReleasesResultWhenFunctionRaises;

    [Test]
    procedure MapEnumerableReleasesResultWhenFunctionRaises;

    [Test]
    procedure MapDictionaryReleasesResultWhenFunctionRaises;

    [Test]
    procedure FilterReleasesResultWhenPredicateRaises;

    [Test]
    procedure JoinWithFunctionKeepsEmptyStrings;

    [Test]
    procedure MinReturnsFirstItemWhenAllValuesAreHighest;

    [Test]
    procedure MaxReturnsFirstItemWhenAllValuesAreLowest;

    [Test]
    procedure MinEmptyListRaises;

    [Test]
    procedure MaxEmptyListRaises;

    [Test]
    procedure JoinEmptyList;

    [Test]
    procedure ZipLeavesRowsToCaller;

    [Test]
    procedure ZipIgnoresExtraItems;

    [Test]
    procedure ZipShorterListRaises;

    [Test]
    procedure JoinInterfaceKeepsEmptyStrings;

    [Test]
    procedure JoinInterfaceWithFunctionKeepsEmptyStrings;

    [Test]
    procedure ZipInterface;

    [Test]
    procedure ZipInterfaceIgnoresExtraItems;

    [Test]
    procedure ZipInterfaceShorterListRaises;

    [Test]
    procedure ZipInterfaceEmptyList;
  end;

  TMyRec = record
    Id: Integer;
    SomeValue: Integer;

    class function New(const A, B: Integer): TMyRec; static;
  end;

implementation

uses
  Underscore.Delphi,
  Variants,
  Spring.Collections,
  System.Generics.Collections,
  System.SysUtils;

type
  TIntfPair = System.Generics.Collections.TPair<Integer, IInterface>;

function KeepAssigned(const Value: IInterface): IInterface;
begin
  if not Assigned(Value) then
    raise EArgumentException.Create('Value is not assigned');

  Result := Value;
end;

function KeepAssignedValue(const Item: TIntfPair): IInterface;
begin
  Result := KeepAssigned(Item.Value);
end;

function IsAssigned(const Value: IInterface): Boolean;
begin
  Result := Assigned(KeepAssigned(Value));
end;

function KeepString(const Value: string): string;
begin
  Result := Value;
end;

function SomeValueOfRec(const Item: TMyRec): Integer;
begin
  Result := Item.SomeValue;
end;

{ TUnderscoreDelphiTest }

procedure TUnderscoreDelphiTest.IntersectionEmpty;
var
  ListOne: IList<Integer>;
  ListTwo: IList<Integer>;
  Intersected: IList<Integer>;
begin
  ListOne := TCollections.CreateList<Integer>;
  ListTwo := TCollections.CreateList<Integer>;

  Intersected := _.Intersection<Integer>(ListOne, ListTwo);

  Assert.AreEqual(0, Integer(Intersected.Count));
end;

procedure TUnderscoreDelphiTest.EveryFalse;
var
  List: IList<Integer>;
begin
  List := TCollections.CreateList<Integer>;
  List.Add(2);
  List.Add(4);
  List.Add(5);

  Assert.IsFalse(
    List.All(
      function(const Value: Integer): Boolean
      begin
        Result := Value mod 2 = 0;
      end)
  );
end;

procedure TUnderscoreDelphiTest.EveryFalseTList;
var
  List: TList<Integer>;
begin
  List := TList<Integer>.Create;
  List.Add(2);
  List.Add(4);
  List.Add(5);

  Assert.IsFalse(
    _.Every<Integer>(List,
      function(const Value: Integer): Boolean
      begin
        Result := Value mod 2 = 0;
      end)
  );
end;

procedure TUnderscoreDelphiTest.EveryTrue;
var
  List: IList<Integer>;
begin
  List := TCollections.CreateList<Integer>;
  List.Add(2);
  List.Add(4);
  List.Add(6);

  Assert.IsTrue(
    List.All(
      function(const Value: Integer): Boolean
      begin
        Result := Value mod 2 = 0;
      end)
  );
end;

procedure TUnderscoreDelphiTest.Intersection;
var
  ListOne: IList<Integer>;
  ListTwo: IList<Integer>;
  Intersected: IList<Integer>;
begin
  ListOne := TCollections.CreateList<Integer>;
  ListOne.Add(101);
  ListOne.Add(2);
  ListOne.Add(1);
  ListOne.Add(10);

  ListTwo := TCollections.CreateList<Integer>;
  ListTwo.Add(2);
  ListTwo.Add(1);

  Intersected := _.Intersection<Integer>(ListOne, ListTwo);

  Assert.AreEqual(2, Integer(Intersected.Count));
  Assert.IsTrue(Intersected.Contains(1));
  Assert.IsTrue(Intersected.Contains(2));
end;

procedure TUnderscoreDelphiTest.MapDictionary;
var
  Dict: TDictionary<string, TMyRec>;
  Mapped: TList<string>;
begin
  Dict := TDictionary<string, TMyRec>.Create;
  Dict.AddOrSetValue('hello', TMyRec.New(1, 2));
  Dict.AddOrSetValue('world', TMyRec.New(2, 3));
  Dict.AddOrSetValue('etc 123', TMyRec.New(4, 5));

  Mapped := _.Map<string, TMyRec, string>(Dict,
    function(const Item: TPair<string, TMyRec>): string
    begin
      Result := Format('%s = (%2d,%2d)', [Item.Key, Item.Value.Id, Item.Value.SomeValue]);
    end);

  Assert.AreEqual('hello = ( 1, 2)', Mapped[0]);
  Assert.AreEqual('world = ( 2, 3)', Mapped[1]);
  Assert.AreEqual('etc 123 = ( 4, 5)', Mapped[2]);
end;

procedure TUnderscoreDelphiTest.MapEmptyList;
var
  ListOne: TList<Integer>;
  ListTwo: TList<string>;
begin
  ListOne := TList<Integer>.Create;

  ListTwo := _.Map<Integer, string>(ListOne,
    function(const Item: Integer): string
    begin
      Result := Item.ToString;
    end);

  Assert.AreEqual(Integer(ListTwo.Count), 0);
end;

procedure TUnderscoreDelphiTest.Where;
var
  ListIn: IList<Integer>;
  ListOut: IEnumerable<Integer>;
begin
  ListIn := TCollections.CreateList<Integer>;
  ListIn.Add(101);
  ListIn.Add(2);
  ListIn.Add(1);
  ListIn.Add(10);

  ListOut := ListIn.Where(
    function(const Value: Integer): Boolean
    begin
      Result := Value mod 2 = 0;
    end);

  Assert.AreEqual(2, Integer(ListOut.Count));
  Assert.IsTrue(ListOut.Contains(2));
  Assert.IsTrue(ListOut.Contains(10));
end;

procedure TUnderscoreDelphiTest.Filter;
var
  ListIn: TList<Integer>;
  ListOut: TList<Integer>;
begin
  ListIn := TList<Integer>.Create;
  ListIn.Add(101);
  ListIn.Add(2);
  ListIn.Add(1);
  ListIn.Add(10);

  ListOut := _.Filter<Integer>(ListIn,
    function(const Value: Integer): Boolean
    begin
      Result := Value mod 2 = 0;
    end);

  Assert.AreEqual(2, Integer(ListOut.Count));
  Assert.IsTrue(ListOut.Contains(2));
  Assert.IsTrue(ListOut.Contains(10));
end;

procedure TUnderscoreDelphiTest.MapEmptySpringList;
var
  ListOne: IList<Integer>;
  ListTwo: IList<string>;
begin
  ListOne := TCollections.CreateList<Integer>;

  ListTwo := _.Map<Integer, string>(ListOne,
    function(const Item: Integer): string
    begin
      Result := Item.ToString;
    end);

  Assert.AreEqual(Integer(ListTwo.Count), 0);
end;

procedure TUnderscoreDelphiTest.MapIntToStringList;
var
  ListOne: TList<Integer>;
  ListTwo: TList<string>;
begin
  ListOne := TList<Integer>.Create;
  ListOne.Add(1);
  ListOne.Add(2);

  ListTwo := _.Map<Integer, string>(ListOne,
    function(const Item: Integer): string
    begin
      Result := Item.ToString;
    end);

  Assert.AreEqual(Integer(ListTwo.Count), 2);
  Assert.AreEqual(ListTwo[0], '1');
  Assert.AreEqual(ListTwo[1], '2');
end;

procedure TUnderscoreDelphiTest.MapPInt;
var
  ListOne: IList<Integer>;
  ListTwo: IList<string>;
  Idx: Integer;
begin
  ListOne := TCollections.CreateList<Integer>;
  for Idx := 0 to 65535 do
  begin
    ListOne.Add(Idx);
  end;

  ListTwo := _.MapP<Integer, string>(ListOne,
    function(const Item: Integer): string
    begin
      Result := Item.ToString;
    end);

  Assert.AreEqual(ListTwo.Count, ListOne.Count);
  Assert.AreEqual(ListTwo[0], '0');
  Assert.AreEqual(ListTwo[1], '1');
  Assert.AreEqual(ListTwo[3333], '3333');
  Assert.AreEqual(ListTwo[9999], '9999');
  Assert.AreEqual(ListTwo[ListTwo.Count - 1], (ListTwo.Count - 1).ToString);
end;

procedure TUnderscoreDelphiTest.MapIntEnumerable;
var
  ListOne: TStack<Integer>;
  ListTwo: TList<string>;
begin
  ListOne := TStack<Integer>.Create;
  ListOne.Push(1);
  ListOne.Push(2);

  ListTwo := _.Map<Integer, string>(ListOne,
    function(const Item: Integer): string
    begin
      Result := Item.ToString;
    end);

  Assert.AreEqual(Integer(ListTwo.Count), 2);
  Assert.AreEqual(ListTwo[0], '1');
  Assert.AreEqual(ListTwo[1], '2');
end;

procedure TUnderscoreDelphiTest.ReduceEmptyList;
var
  ListOne: TList<Integer>;
  Value: Integer;
begin
  ListOne := TList<Integer>.Create;

  Value := _.Reduce<Integer>(ListOne,
    function(const Current, Item: Integer): Integer
    begin
      Result := Current + Item;
    end,
    0);

  Assert.AreEqual(Value, 0);
end;

procedure TUnderscoreDelphiTest.ReduceIntList;
var
  ListOne: TList<Integer>;
  Value: Integer;
begin
  ListOne := TList<Integer>.Create;
  ListOne.Add(1);
  ListOne.Add(3);
  ListOne.Add(9);

  Value := _.Reduce<Integer>(ListOne,
    function(const Current, Item: Integer): Integer
    begin
      Result := Current + Item;
    end,
    0);

  Assert.AreEqual(Value, 13);
end;

procedure TUnderscoreDelphiTest.ReduceIntListToString;
var
  ListOne: TList<Integer>;
  Value: string;
begin
  ListOne := TList<Integer>.Create;
  ListOne.Add(1);
  ListOne.Add(3);
  ListOne.Add(9);

  Value := _.Reduce<Integer, string>(ListOne,
    function(const Current: string; const Item: Integer): string
    begin
      if Current.IsEmpty then
        Result := Item.ToString
      else
        Result := Current + ';' + Item.ToString;
    end,
    String.Empty);

  Assert.AreEqual(Value, '1;3;9');
end;

procedure TUnderscoreDelphiTest.ReduceIntDictionary;
var
  ListOne: TDictionary<Integer, Integer>;
  Value: TPair<Integer, Integer>;
begin
  ListOne := TDictionary<Integer, Integer>.Create;
  ListOne.AddOrSetValue(0, 4);
  ListOne.AddOrSetValue(1, 5);
  ListOne.AddOrSetValue(2, 2);

  Value := _.Reduce<TPair<Integer, Integer>>(ListOne,
    function(const Current, Item: TPair<Integer, Integer>): TPair<Integer, Integer>
    begin
      Result.Value := Current.Value + Item.Value;
    end,
    TPair<Integer, Integer>.Create(0, 0));

  Assert.AreEqual(Value.Value, 11);
end;

procedure TUnderscoreDelphiTest.Zip;
var
  Lists: TList<TList<Variant>>;
  ZippedList: TList<TList<Variant>>;
begin
  Lists := TList<TList<Variant>>.Create;
  Lists.Add(TList<Variant>.Create);
  Lists.Add(TList<Variant>.Create);
  Lists.Add(TList<Variant>.Create);
  Lists.Add(TList<Variant>.Create);

  Lists[0].AddRange(['moe', 'larry', 'curly']);
  Lists[1].AddRange([30, 40, 50]);
  Lists[2].AddRange([true, false, false]);
  Lists[3].AddRange(['perry', 'mary', 'zeke']);

  ZippedList := _.Zip<Variant>(Lists);
  Assert.AreEqual(3, Integer(ZippedList.Count));

  Assert.AreEqual('moe', VarToStr(ZippedList[0][0]));
  Assert.AreEqual('30', VarToStr(ZippedList[0][1]));
  Assert.AreEqual('True', VarToStr(ZippedList[0][2]));
  Assert.AreEqual('perry', VarToStr(ZippedList[0][3]));

  Assert.AreEqual('larry', VarToStr(ZippedList[1][0]));
  Assert.AreEqual('40', VarToStr(ZippedList[1][1]));
  Assert.AreEqual('False', VarToStr(ZippedList[1][2]));
  Assert.AreEqual('mary', VarToStr(ZippedList[1][3]));

  Assert.AreEqual('curly', VarToStr(ZippedList[2][0]));
  Assert.AreEqual('50', VarToStr(ZippedList[2][1]));
  Assert.AreEqual('False', VarToStr(ZippedList[2][2]));
  Assert.AreEqual('zeke', VarToStr(ZippedList[2][3]));
end;

procedure TUnderscoreDelphiTest.Test123;
var
  InList: IList<Integer>;
  OutValue: string;
  MappedList: IList<String>;
begin
  InList := TCollections.CreateList<Integer>;
  InList.Add(2);
  InList.Add(6);
  InList.Add(1);

  MappedList := _.Map<Integer, string>(
    InList,
    function(const Value: Integer): string
    begin
      Result := Value.ToString;
    end);

//  Sum := InList.Aggregate(
//    function(A, B: Integer): Integer
//    begin
//      Result := A + B;
//    end);
//
//  Assert.AreEqual(9, Sum);

  OutValue := _.Reduce<string>(MappedList,
    function(const Current, Value: string): string
    begin
      if Current.IsEmpty then
        Result := Value
      else
        Result := Current + ';' + Value;
    end,
    String.Empty);

  Assert.AreEqual('2;6;1', OutValue);
end;

procedure TUnderscoreDelphiTest.CastMap;
var
  InList: IList<Integer>;
  OutList: IEnumerable<Variant>;
begin
  InList := TCollections.CreateList<Integer>;
  InList.Add(2);
  InList.Add(6);
  InList.Add(1);

  OutList := TEnumerable.OfType<Integer, Variant>(InList);

  Assert.AreEqual(3, Integer(OutList.Count));
end;

procedure TUnderscoreDelphiTest.Difference;
var
  ListOne: IList<Integer>;
  ListTwo: IList<Integer>;
  ResultSet: IList<Integer>;
begin
  ListOne := TCollections.CreateList<Integer>;
  ListOne.Add(101);
  ListOne.Add(2);
  ListOne.Add(1);
  ListOne.Add(10);

  ListTwo := TCollections.CreateList<Integer>;
  ListTwo.Add(3);
  ListTwo.Add(2);
  ListTwo.Add(1);

  ResultSet := _.Difference<Integer>(ListOne, ListTwo);

  Assert.AreEqual(2, Integer(ResultSet.Count));
  Assert.IsTrue(ResultSet.Contains(101));
  Assert.IsTrue(ResultSet.Contains(10));
end;

procedure TUnderscoreDelphiTest.Union;
var
  ListOne: IList<Integer>;
  ListTwo: IList<Integer>;
  ResultSet: IList<Integer>;
begin
  ListOne := TCollections.CreateList<Integer>;
  ListOne.Add(101);
  ListOne.Add(2);
  ListOne.Add(1);
  ListOne.Add(10);

  ListTwo := TCollections.CreateList<Integer>;
  ListTwo.Add(3);
  ListTwo.Add(2);
  ListTwo.Add(1);

  ResultSet := _.Union<Integer>(ListOne, ListTwo);

  Assert.AreEqual(5, Integer(ResultSet.Count));
  Assert.IsTrue(ResultSet.Contains(101));
  Assert.IsTrue(ResultSet.Contains(2));
  Assert.IsTrue(ResultSet.Contains(1));
  Assert.IsTrue(ResultSet.Contains(10));
  Assert.IsTrue(ResultSet.Contains(3));
end;

procedure TUnderscoreDelphiTest.Uniq;
var
  List: TList<Integer>;
  OutList: TList<Integer>;
begin
  List := TList<Integer>.Create;
  List.Add(1);
  List.Add(4);
  List.Add(4);
  List.Add(5);

  OutList := _.Uniq<Integer>(List);

  Assert.AreEqual(3, Integer(OutList.Count));
  Assert.AreEqual(1, OutList[0]);
  Assert.AreEqual(4, OutList[1]);
  Assert.AreEqual(5, OutList[2]);
end;

procedure TUnderscoreDelphiTest.Find;
var
  List: TList<Integer>;
  OutValue: Integer;
begin
  List := TList<Integer>.Create;
  List.Add(1);
  List.Add(4);
  List.Add(5);

  OutValue := _.Find<Integer>(List,
      function(const Value: Integer): Boolean
      begin
        Result := Value mod 2 = 0;
      end);

  Assert.AreEqual(4, OutValue);
end;

procedure TUnderscoreDelphiTest.FindNothing;
var
  List: TList<Integer>;
begin
  List := TList<Integer>.Create;
  List.Add(1);
  List.Add(3);
  List.Add(5);

  Assert.WillRaise(
    procedure
    begin
      _.Find<Integer>(List,
          function(const Value: Integer): Boolean
          begin
            Result := Value mod 2 = 0;
          end)
    end);
end;

procedure TUnderscoreDelphiTest.FindOrDefault;
var
  List: TList<Integer>;
begin
  List := TList<Integer>.Create;
  List.Add(1);
  List.Add(3);
  List.Add(5);

  Assert.AreEqual(3,
    _.FindOrDefault<Integer>(List,
      function(const Value: Integer): Boolean
      begin
        Result := Value = 3;
      end, -1));

  Assert.AreEqual(-1,
    _.FindOrDefault<Integer>(List,
      function(const Value: Integer): Boolean
      begin
        Result := Value mod 2 = 0;
      end, -1));
end;

procedure TUnderscoreDelphiTest.Join;
var
  InList: IList<Integer>;
  OutValue: string;
begin
  InList := TCollections.CreateList<Integer>;
  InList.Add(2);
  InList.Add(6);
  InList.Add(1);

  OutValue := _.Join<Integer>(InList,
    function(const Value: Integer): string
    begin
      Result := Value.ToString;
    end,
    ';');

  Assert.AreEqual('2;6;1', OutValue);
end;

procedure TUnderscoreDelphiTest.Max;
var
  List: TList<TMyRec>;
  OutValue: TMyRec;
  A, B, C: TMyRec;
begin
  A.Id := 1;
  A.SomeValue := 2;
  B.Id := 2;
  B.SomeValue := 6;
  C.Id := 3;
  C.SomeValue := 1;

  List := TList<TMyRec>.Create;
  List.Add(A);
  List.Add(B);
  List.Add(C);

  OutValue := _.Max<TMyRec>(List,
    function(const Item: TMyRec): Integer
    begin
      Result := Item.SomeValue;
    end);

  Assert.AreEqual(B.Id, OutValue.Id);
  Assert.AreEqual(B.SomeValue, OutValue.SomeValue);
end;

procedure TUnderscoreDelphiTest.Min;
var
  List: TList<TMyRec>;
  OutValue: TMyRec;
  A, B, C: TMyRec;
begin
  A.Id := 1;
  A.SomeValue := 2;
  B.Id := 2;
  B.SomeValue := 6;
  C.Id := 3;
  C.SomeValue := 1;

  List := TList<TMyRec>.Create;
  List.Add(A);
  List.Add(B);
  List.Add(C);

  OutValue := _.Min<TMyRec>(List,
    function(const Item: TMyRec): Integer
    begin
      Result := Item.SomeValue;
    end);

  Assert.AreEqual(C.Id, OutValue.Id);
  Assert.AreEqual(C.SomeValue, OutValue.SomeValue);
end;

procedure TUnderscoreDelphiTest.MapReleasesResultWhenFunctionRaises;
var
  Tracked: TInterfacedObject;
  Reference: IInterface;
  List: TList<IInterface>;
  HasRaised: Boolean;
begin
  Tracked := TInterfacedObject.Create;
  Reference := Tracked;
  HasRaised := False;

  List := TList<IInterface>.Create;
  try
    List.Add(Reference);
    List.Add(nil);

    try
      _.Map<IInterface, IInterface>(List, KeepAssigned);
    except
      on EArgumentException do
        HasRaised := True;
    end;

    Assert.IsTrue(HasRaised);
    Assert.AreEqual(2, Tracked.RefCount);
  finally
    List.Free;
  end;
end;

procedure TUnderscoreDelphiTest.MapEnumerableReleasesResultWhenFunctionRaises;
var
  Tracked: TInterfacedObject;
  Reference: IInterface;
  List: TQueue<IInterface>;
  HasRaised: Boolean;
begin
  Tracked := TInterfacedObject.Create;
  Reference := Tracked;
  HasRaised := False;

  List := TQueue<IInterface>.Create;
  try
    List.Enqueue(Reference);
    List.Enqueue(nil);

    try
      _.Map<IInterface, IInterface>(List, KeepAssigned);
    except
      on EArgumentException do
        HasRaised := True;
    end;

    Assert.IsTrue(HasRaised);
    Assert.AreEqual(2, Tracked.RefCount);
  finally
    List.Free;
  end;
end;

procedure TUnderscoreDelphiTest.MapDictionaryReleasesResultWhenFunctionRaises;
var
  Tracked: TInterfacedObject;
  Reference: IInterface;
  List: TDictionary<Integer, IInterface>;
  Key: Integer;
  HasRaised: Boolean;
begin
  Tracked := TInterfacedObject.Create;
  Reference := Tracked;
  HasRaised := False;

  List := TDictionary<Integer, IInterface>.Create;
  try
    for Key := 1 to 20 do
    begin
      List.Add(Key, Reference);
    end;
    List.Add(21, nil);

    try
      _.Map<Integer, IInterface, IInterface>(List, KeepAssignedValue);
    except
      on EArgumentException do
        HasRaised := True;
    end;

    Assert.IsTrue(HasRaised);
    Assert.AreEqual(21, Tracked.RefCount);
  finally
    List.Free;
  end;
end;

procedure TUnderscoreDelphiTest.FilterReleasesResultWhenPredicateRaises;
var
  Tracked: TInterfacedObject;
  Reference: IInterface;
  List: TList<IInterface>;
  HasRaised: Boolean;
begin
  Tracked := TInterfacedObject.Create;
  Reference := Tracked;
  HasRaised := False;

  List := TList<IInterface>.Create;
  try
    List.Add(Reference);
    List.Add(nil);

    try
      _.Filter<IInterface>(List, IsAssigned);
    except
      on EArgumentException do
        HasRaised := True;
    end;

    Assert.IsTrue(HasRaised);
    Assert.AreEqual(2, Tracked.RefCount);
  finally
    List.Free;
  end;
end;

procedure TUnderscoreDelphiTest.JoinWithFunctionKeepsEmptyStrings;
var
  List: TList<string>;
begin
  List := TList<string>.Create;
  try
    List.Add('');
    List.Add('');
    List.Add('a');
    List.Add('');
    List.Add('b');
    List.Add('');

    Assert.AreEqual(',,a,,b,', _.Join<string>(List, KeepString, ','));
  finally
    List.Free;
  end;
end;

procedure TUnderscoreDelphiTest.MinReturnsFirstItemWhenAllValuesAreHighest;
var
  List: TList<TMyRec>;
  OutValue: TMyRec;
begin
  List := TList<TMyRec>.Create;
  try
    List.Add(TMyRec.New(1, High(Integer)));
    List.Add(TMyRec.New(2, High(Integer)));

    OutValue := _.Min<TMyRec>(List, SomeValueOfRec);

    Assert.AreEqual(1, OutValue.Id);
  finally
    List.Free;
  end;
end;

procedure TUnderscoreDelphiTest.MaxReturnsFirstItemWhenAllValuesAreLowest;
var
  List: TList<TMyRec>;
  OutValue: TMyRec;
begin
  List := TList<TMyRec>.Create;
  try
    List.Add(TMyRec.New(1, Low(Integer)));
    List.Add(TMyRec.New(2, Low(Integer)));

    OutValue := _.Max<TMyRec>(List, SomeValueOfRec);

    Assert.AreEqual(1, OutValue.Id);
  finally
    List.Free;
  end;
end;

procedure TUnderscoreDelphiTest.MinEmptyListRaises;
var
  List: TList<TMyRec>;
  HasRaised: Boolean;
begin
  HasRaised := False;

  List := TList<TMyRec>.Create;
  try
    try
      _.Min<TMyRec>(List, SomeValueOfRec);
    except
      on ENotSupportedException do
        HasRaised := True;
    end;

    Assert.IsTrue(HasRaised);
  finally
    List.Free;
  end;
end;

procedure TUnderscoreDelphiTest.MaxEmptyListRaises;
var
  List: TList<TMyRec>;
  HasRaised: Boolean;
begin
  HasRaised := False;

  List := TList<TMyRec>.Create;
  try
    try
      _.Max<TMyRec>(List, SomeValueOfRec);
    except
      on ENotSupportedException do
        HasRaised := True;
    end;

    Assert.IsTrue(HasRaised);
  finally
    List.Free;
  end;
end;

procedure TUnderscoreDelphiTest.ZipLeavesRowsToCaller;
var
  Tracked: TInterfacedObject;
  Reference: IInterface;
  Lists: TObjectList<TList<IInterface>>;
  Zipped: TList<TList<IInterface>>;
  Rows: TObjectList<TList<IInterface>>;
begin
  Tracked := TInterfacedObject.Create;
  Reference := Tracked;

  Lists := TObjectList<TList<IInterface>>.Create;
  try
    Lists.Add(TList<IInterface>.Create);
    Lists.Add(TList<IInterface>.Create);
    Lists[0].Add(Reference);
    Lists[1].Add(Reference);

    Zipped := _.Zip<IInterface>(Lists);
    Assert.AreEqual(5, Tracked.RefCount);

    Rows := TObjectList<TList<IInterface>>.Create;
    try
      Rows.AddRange(Zipped);
      Zipped.Free;
      Assert.AreEqual(5, Tracked.RefCount);
    finally
      Rows.Free;
    end;

    Assert.AreEqual(3, Tracked.RefCount);
  finally
    Lists.Free;
  end;
end;

procedure TUnderscoreDelphiTest.ZipIgnoresExtraItems;
var
  Lists: TObjectList<TList<Integer>>;
  Zipped: TList<TList<Integer>>;
  Row: TList<Integer>;
begin
  Lists := TObjectList<TList<Integer>>.Create;
  try
    Lists.Add(TList<Integer>.Create);
    Lists.Add(TList<Integer>.Create);
    Lists[0].Add(1);
    Lists[1].AddRange([3, 4]);

    Zipped := _.Zip<Integer>(Lists);
    try
      Assert.AreEqual(1, Integer(Zipped.Count));
      Assert.AreEqual(2, Integer(Zipped[0].Count));
      Assert.AreEqual(1, Zipped[0][0]);
      Assert.AreEqual(3, Zipped[0][1]);
    finally
      for Row in Zipped do
      begin
        Row.Free;
      end;

      Zipped.Free;
    end;
  finally
    Lists.Free;
  end;
end;

procedure TUnderscoreDelphiTest.ZipShorterListRaises;
var
  Tracked: TInterfacedObject;
  Reference: IInterface;
  Lists: TObjectList<TList<IInterface>>;
  HasRaised: Boolean;
begin
  Tracked := TInterfacedObject.Create;
  Reference := Tracked;
  HasRaised := False;

  Lists := TObjectList<TList<IInterface>>.Create;
  try
    Lists.Add(TList<IInterface>.Create);
    Lists.Add(TList<IInterface>.Create);
    Lists[0].AddRange([Reference, Reference]);
    Lists[1].Add(Reference);

    try
      _.Zip<IInterface>(Lists);
    except
      on EArgumentOutOfRangeException do
        HasRaised := True;
    end;

    Assert.IsTrue(HasRaised);
    Assert.AreEqual(4, Tracked.RefCount);
  finally
    Lists.Free;
  end;
end;

procedure TUnderscoreDelphiTest.JoinEmptyList;
begin
  Assert.AreEqual('', _.Join(TCollections.CreateList<string>, ','));
end;

procedure TUnderscoreDelphiTest.JoinInterfaceKeepsEmptyStrings;
var
  List: IList<string>;
begin
  List := TCollections.CreateList<string>(['', '', 'a', '', 'b', '']);

  Assert.AreEqual(',,a,,b,', _.Join(List, ','));
end;

procedure TUnderscoreDelphiTest.JoinInterfaceWithFunctionKeepsEmptyStrings;
var
  List: IList<string>;
begin
  List := TCollections.CreateList<string>(['', '', 'a', '', 'b', '']);

  Assert.AreEqual(',,a,,b,', _.Join<string>(List, KeepString, ','));
end;

procedure TUnderscoreDelphiTest.ZipInterface;
var
  Lists: IList<IEnumerable<Integer>>;
  Zipped: IList<IList<Integer>>;
begin
  Lists := TCollections.CreateList<IEnumerable<Integer>>;
  Lists.Add(TCollections.CreateList<Integer>([1, 2, 3]));
  Lists.Add(TCollections.CreateList<Integer>([4, 5, 6]));

  Zipped := _.Zip<Integer>(Lists);

  Assert.AreEqual(3, Integer(Zipped.Count));
  Assert.IsTrue(Zipped[0].EqualsTo([1, 4]));
  Assert.IsTrue(Zipped[1].EqualsTo([2, 5]));
  Assert.IsTrue(Zipped[2].EqualsTo([3, 6]));
end;

procedure TUnderscoreDelphiTest.ZipInterfaceIgnoresExtraItems;
var
  Lists: IList<IEnumerable<Integer>>;
  Zipped: IList<IList<Integer>>;
begin
  Lists := TCollections.CreateList<IEnumerable<Integer>>;
  Lists.Add(TCollections.CreateList<Integer>([1]));
  Lists.Add(TCollections.CreateList<Integer>([3, 4]));

  Zipped := _.Zip<Integer>(Lists);

  Assert.AreEqual(1, Integer(Zipped.Count));
  Assert.IsTrue(Zipped[0].EqualsTo([1, 3]));
end;

procedure TUnderscoreDelphiTest.ZipInterfaceShorterListRaises;
var
  Lists: IList<IEnumerable<Integer>>;
begin
  Lists := TCollections.CreateList<IEnumerable<Integer>>;
  Lists.Add(TCollections.CreateList<Integer>([1, 2]));
  Lists.Add(TCollections.CreateList<Integer>([3]));

  Assert.WillRaise(
    procedure
    begin
      _.Zip<Integer>(Lists);
    end,
    EArgumentOutOfRangeException);
end;

procedure TUnderscoreDelphiTest.ZipInterfaceEmptyList;
var
  Lists: IList<IEnumerable<Integer>>;
begin
  Lists := TCollections.CreateList<IEnumerable<Integer>>;

  Assert.AreEqual(0, Integer(_.Zip<Integer>(Lists).Count));
end;

{ TMyRec }

class function TMyRec.New(const A, B: Integer): TMyRec;
begin
  Result.Id := A;
  Result.SomeValue := B;
end;

initialization
  TDUnitX.RegisterTestFixture(TUnderscoreDelphiTest);
end.
