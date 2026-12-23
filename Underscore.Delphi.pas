unit Underscore.Delphi;

interface

uses
  System.Generics.Collections,
  Spring,
  Spring.Collections,
  System.SysUtils;

type
  _Func<T, TResult> = reference to function(const arg: T): TResult;
  _Func<A, B, TResult> = reference to function(const arga: A; const argb: B): TResult;
  _Predicate<T> = reference to function(const arg: T): Boolean;

  _ = class
  public
    class function Map<T, S>(const List: TList<T>; const MapFunc: _Func<T, S>): TList<S>; overload;
    class function Map<T, S>(const List: TEnumerable<T>; const MapFunc: _Func<T, S>): TList<S>; overload;
    class function Map<T, S>(const List: IEnumerable<T>; const MapFunc: _Func<T, S>): IList<S>; overload;
    class function Map<T, V, S>(const List: TDictionary<T, V>; const MapFunc: _Func<System.Generics.Collections.TPair<T,V>, S>): TList<S>; overload;
    class function Map<T, V, S>(const List: IDictionary<T, V>; const MapFunc: _Func<TPair<T,V>, S>): IList<S>; overload;

    class function MapP<T, S>(const List: IEnumerable<T>; const MapFunc: _Func<T, S>): IList<S>;

    class function Reduce<T>(const List: TEnumerable<T>; const ReduceFunc: _Func<T, T, T>; const InitialValue: T): T; overload;
    class function Reduce<T,S>(const List: TEnumerable<T>; const ReduceFunc: _Func<S, T, S>; const InitialValue: S): S; overload;
    class function Reduce<T>(const List: IEnumerable<T>; const ReduceFunc: _Func<T, T, T>; const InitialValue: T): T; overload;
    class function Reduce<T,S>(const List: IEnumerable<T>; const ReduceFunc: _Func<S, T, S>; const InitialValue: S): S; overload;

    // The caller owns the rows as well as the result: free every row first, then the result.
    class function Zip<T>(const Lists: TList<TList<T>>): TList<TList<T>>; overload;
    class function Zip<T>(const Lists: IEnumerable<IEnumerable<T>>): IList<IList<T>>; overload;

    class function Intersection<T: record>(const A, B: IEnumerable<T>): IList<T>;
    class function Difference<T: record>(const A, B: IEnumerable<T>): IList<T>;
    class function Union<T: record>(const A, B: IEnumerable<T>): IList<T>;

    class function Every<T>(const List: TList<T>; const Predicate: _Predicate<T>): Boolean;

    class function Filter<T>(const List: TList<T>; const Predicate: _Predicate<T>): TList<T>; overload;
    class function Filter<T>(const List: TArray<T>; const Predicate: _Predicate<T>): IList<T>; overload;

    class function Join<T>(const List: IEnumerable<T>; const JoinFunc: _Func<T, string>; const Separator: string): string; overload;
    class function Join<T>(const List: TList<T>; const JoinFunc: _Func<T, string>; const Separator: string): string; overload;
    class function Join(const List: IEnumerable<string>; const Separator: string): string; overload;

    class function Find<T>(const List: TList<T>; const Predicate: _Predicate<T>): T;
    class function FindOrDefault<T>(const List: TList<T>; const Predicate: _Predicate<T>; const Default: T): T;

    class function Min<T>(const List: TList<T>; const ValueFunc: _Func<T, Integer>): T;
    class function Max<T>(const List: TList<T>; const ValueFunc: _Func<T, Integer>): T;

    class function Uniq<T>(const List: IEnumerable<T>): IList<T>; overload;
    class function Uniq<T>(const List: TList<T>): TList<T>; overload;
  end;

implementation

uses
  System.Threading;

class function _.Map<T, S>(const List: TList<T>; const MapFunc: _Func<T, S>): TList<S>;
var
  Item: T;
begin
  Result := TList<S>.Create;
  try
    Result.Capacity := List.Count;
    for Item in List do
    begin
      Result.Add(MapFunc(Item));
    end;
  except
    Result.Free;
    raise;
  end;
end;

class function _.Map<T, S>(const List: TEnumerable<T>; const MapFunc: _Func<T, S>): TList<S>;
var
  Item: T;
begin
  Result := TList<S>.Create;
  try
    for Item in List do
    begin
      Result.Add(MapFunc(Item));
    end;
  except
    Result.Free;
    raise;
  end;
end;

class function _.Difference<T>(const A, B: IEnumerable<T>): IList<T>;
var
  Item: T;
begin
  Result := TCollections.CreateList<T>;
  Result.Capacity := A.Count + B.Count;

  for Item in A do
  begin
    if not B.Contains(Item) then
      Result.Add(Item);
  end;
end;

class function _.Every<T>(const List: TList<T>; const Predicate: _Predicate<T>): Boolean;
var
  Item: T;
begin
  Result := True;

  for Item in list do
  begin
    if not Predicate(Item) then
    begin
      Result := False;
      Exit;
    end;
  end;
end;

class function _.Filter<T>(const List: TArray<T>; const Predicate: _Predicate<T>): IList<T>;
var
  Item: T;
begin
  Result := TCollections.CreateList<T>;
  Result.Capacity := Length(List);

  for Item in List do
  begin
    if Predicate(Item) then
      Result.Add(Item);
  end;
end;

class function _.Find<T>(const List: TList<T>; const Predicate: _Predicate<T>): T;
var
  Item: T;
begin
  for Item in List do
  begin
    if Predicate(Item) then
    begin
      Result := Item;
      Exit;
    end;
  end;

  raise EInvalidOperationException.Create('No item found');
end;

class function _.FindOrDefault<T>(const List: TList<T>; const Predicate: _Predicate<T>; const Default: T): T;
var
  Item: T;
begin
  Result := Default;

  for Item in List do
  begin
    if Predicate(Item) then
    begin
      Result := Item;
      Exit;
    end;
  end;
end;

class function _.Filter<T>(const List: TList<T>; const Predicate: _Predicate<T>): TList<T>;
var
  Item: T;
begin
  Result := TList<T>.Create;
  try
    Result.Capacity := List.Count;

    for Item in List do
    begin
      if Predicate(Item) then
        Result.Add(Item);
    end;
  except
    Result.Free;
    raise;
  end;
end;

class function _.Intersection<T>(const A, B: IEnumerable<T>): IList<T>;
var
  Item: T;
begin
  Result := TCollections.CreateList<T>;
  Result.Capacity := A.Count + B.Count;

  for Item in A do
  begin
    if B.Contains(Item) then
      Result.Add(Item);
  end;
end;

class function _.Join(const List: IEnumerable<string>; const Separator: string): string;
var
  Value: string;
  IsFirst: Boolean;
begin
  Result := String.Empty;
  IsFirst := True;

  for Value in List do
  begin
    if IsFirst then
      Result := Value
    else
      Result := Result + Separator + Value;

    IsFirst := False;
  end;
end;

class function _.Join<T>(const List: TList<T>; const JoinFunc: _Func<T, string>; const Separator: string): string;
var
  Value: string;
  Item: T;
  IsFirst: Boolean;
begin
  Result := String.Empty;
  IsFirst := True;

  for Item in List do
  begin
    Value := JoinFunc(Item);
    if IsFirst then
      Result := Value
    else
      Result := Result + Separator + Value;

    IsFirst := False;
  end;
end;

class function _.Join<T>(const List: IEnumerable<T>; const JoinFunc: _Func<T, string>; const Separator: string): string;
var
  Value: string;
  Item: T;
  IsFirst: Boolean;
begin
  Result := String.Empty;
  IsFirst := True;

  for Item in List do
  begin
    Value := JoinFunc(Item);
    if IsFirst then
      Result := Value
    else
      Result := Result + Separator + Value;

    IsFirst := False;
  end;
end;

class function _.Union<T>(const A, B: IEnumerable<T>): IList<T>;
var
  Item: T;
begin
  Result := TCollections.CreateList<T>;
  Result.Capacity := A.Count + B.Count;

  for Item in A do
  begin
    if not Result.Contains(Item) then
      Result.Add(Item);
  end;

  for Item in B do
  begin
    if not Result.Contains(Item) then
      Result.Add(Item);
  end;
end;

class function _.Uniq<T>(const List: TList<T>): TList<T>;
begin
  Result := TList<T>.Create;
  Result.Capacity := List.Count;
  for var Item in List do
  begin
    if not Result.Contains(Item) then
      Result.Add(Item);
  end;
end;

class function _.Uniq<T>(const List: IEnumerable<T>): IList<T>;
begin
  Result := TCollections.CreateList<T>;
  Result.Capacity := List.Count;
  for var Item in List do
  begin
    if not Result.Contains(Item) then
      Result.Add(Item);
  end;
end;

class function _.Map<T, S>(const List: IEnumerable<T>; const MapFunc: _Func<T, S>): IList<S>;
var
  Item: T;
begin
  Result := TCollections.CreateList<S>;
  Result.Capacity := List.Count;

  for Item in List do
    Result.Add(MapFunc(Item));
end;

class function _.Map<T, V, S>(const List: TDictionary<T, V>; const MapFunc: _Func<System.Generics.Collections.TPair<T, V>, S>): TList<S>;
var
  Item: System.Generics.Collections.TPair<T, V>;
begin
  Result := TList<S>.Create;
  try
    Result.Capacity := List.Count;

    for Item in List do
    begin
      Result.Add(MapFunc(Item));
    end;
  except
    Result.Free;
    raise;
  end;
end;

class function _.Map<T, V, S>(const List: IDictionary<T, V>; const MapFunc: _Func<TPair<T, V>, S>): IList<S>;
var
  Item: TPair<T, V>;
begin
  Result := TCollections.CreateList<S>;
  Result.Capacity := List.Count;

  for Item in List do
    Result.Add(MapFunc(Item));
end;

class function _.MapP<T, S>(const List: IEnumerable<T>; const MapFunc: _Func<T, S>): IList<S>;
var
  Item: T;
  ResultList: IList<S>;
begin
  Result := TCollections.CreateList<S>;
  Result.Capacity := List.Count;

  ResultList := Result;

  for Item in List do
    Result.Add(Default(S));

  TParallel.For(0, List.Count - 1,
    procedure(Idx: Integer)
    begin
      ResultList[Idx] := MapFunc(List.ElementAt(Idx));
    end);
end;

class function _.Reduce<T, S>(const List: TEnumerable<T>; const ReduceFunc: _Func<S, T, S>; const InitialValue: S): S;
var
  Item: T;
begin
  Result := InitialValue;
  for Item in List do
    Result := ReduceFunc(Result, Item);
end;

class function _.Reduce<T>(const List: TEnumerable<T>; const ReduceFunc: _Func<T, T, T>; const InitialValue: T): T;
var
  Item: T;
begin
  Result := InitialValue;
  for Item in List do
    Result := ReduceFunc(Result, Item);
end;

class function _.Reduce<T>(const List: IEnumerable<T>; const ReduceFunc: _Func<T, T, T>; const InitialValue: T): T;
var
  Item: T;
begin
  Result := InitialValue;

  for Item in List do
    Result := ReduceFunc(Result, Item);
end;

class function _.Reduce<T, S>(const List: IEnumerable<T>; const ReduceFunc: _Func<S, T, S>; const InitialValue: S): S;
var
  Item: T;
begin
  Result := InitialValue;

  for Item in List do
    Result := ReduceFunc(Result, Item);
end;

class function _.Zip<T>(const Lists: TList<TList<T>>): TList<TList<T>>;
var
  List: TList<T>;
  Idx: Integer;
begin
  Result := TList<TList<T>>.Create;
  try
    if Lists.Count = 0 then
      Exit;

    Result.Capacity := Lists[0].Count;
    for Idx := 0 to Lists[0].Count - 1 do
    begin
      Result.Add(TList<T>.Create);
    end;

    for List in Lists do
    begin
      for Idx := 0 to Result.Count - 1 do
      begin
        Result[Idx].Add(List[Idx]);
      end;
    end;
  except
    for List in Result do
    begin
      List.Free;
    end;

    Result.Free;
    raise;
  end;
end;

class function _.Zip<T>(const Lists: IEnumerable<IEnumerable<T>>): IList<IList<T>>;
var
  List: IEnumerable<T>;
  Items: IEnumerator<T>;
  Row: IList<T>;
  Idx: Integer;
begin
  Result := TCollections.CreateList<IList<T>>;

  if Lists.Count = 0 then
    Exit;

  for Idx := 0 to Lists.First.Count - 1 do
  begin
    Result.Add(TCollections.CreateList<T>);
  end;

  for List in Lists do
  begin
    Items := List.GetEnumerator;
    for Row in Result do
    begin
      if not Items.MoveNext then
        raise EArgumentOutOfRangeException.Create('List has fewer items than the first list');

      Row.Add(Items.Current);
    end;
  end;
end;

class function _.Min<T>(const List: TList<T>; const ValueFunc: _Func<T, Integer>): T;
var
  Item: T;
  ItemValue: Integer;
  MinValue: Integer;
  Idx: Integer;
begin
  if List.Count = 0 then
    raise ENotSupportedException.Create('No items found');

  Result := List[0];
  MinValue := ValueFunc(Result);

  for Idx := 1 to List.Count - 1 do
  begin
    Item := List[Idx];
    ItemValue := ValueFunc(Item);
    if ItemValue < MinValue then
    begin
      MinValue := ItemValue;
      Result := Item;
    end;
  end;
end;

class function _.Max<T>(const List: TList<T>; const ValueFunc: _Func<T, Integer>): T;
var
  Item: T;
  ItemValue: Integer;
  MaxValue: Integer;
  Idx: Integer;
begin
  if List.Count = 0 then
    raise ENotSupportedException.Create('No items found');

  Result := List[0];
  MaxValue := ValueFunc(Result);

  for Idx := 1 to List.Count - 1 do
  begin
    Item := List[Idx];
    ItemValue := ValueFunc(Item);
    if ItemValue > MaxValue then
    begin
      MaxValue := ItemValue;
      Result := Item;
    end;
  end;
end;

end.
