unit Underscore.Delphi.Springless;

interface

uses
{$ifdef FPC}
  Classes,
  SysUtils,
  Generics.Collections;
{$else}
  System.Classes,
  System.Generics.Collections,
  System.SysUtils;
{$endif}

type
{$ifdef FPC}
  _Func<T, TResult> = function(const arg: T): TResult;
  _Func<A, B, TResult> = function(const arga: A; const argb: B): TResult;
  _Predicate<T> = function(const arg: T): Boolean;
{$else}
  _Func<T, TResult> = reference to function(const arg: T): TResult;
  _Func<A, B, TResult> = reference to function(const arga: A; const argb: B): TResult;
  _Predicate<T> = reference to function(const arg: T): Boolean;
{$endif}

  _ = class
  public
    class function Map<T, S>(const List: TList<T>; const MapFunc: _Func<T, S>): TList<S>; overload;
    class function Map<T, S>(const List: TEnumerable<T>; const MapFunc: _Func<T, S>): TList<S>; overload;
    class function Map<T, V, S>(const List: TDictionary<T, V>; const MapFunc: _Func<TPair<T,V>, S>): TList<S>; overload;
{$ifndef FPC}
    class function Map<T: TCollectionItem; S>(const List: TCollection; const MapFunc: _Func<T, S>): TList<S>; overload;
{$endif}

    class function Reduce<T>(const List: TEnumerable<T>; const ReduceFunc: _Func<T, T, T>; const InitialValue: T): T; overload;
    class function Reduce<T,S>(const List: TEnumerable<T>; const ReduceFunc: _Func<S, T, S>; const InitialValue: S): S; overload;
    class function Reduce<T>(const List: IEnumerable<T>; const ReduceFunc: _Func<T, T, T>; const InitialValue: T): T; overload;
    class function Reduce<T,S>(const List: IEnumerable<T>; const ReduceFunc: _Func<S, T, S>; const InitialValue: S): S; overload;
    class function Reduce<V,U,T>(const Dic: TDictionary<V, U>; const ReduceFunc: _Func<T, TPair<V, U>, T>; const InitialValue: T): T; overload;

{$ifndef FPC}
    // The caller owns the rows as well as the result: free every row first, then the result.
    class function Zip<T>(const Lists: TList<TList<T>>): TList<TList<T>>; overload;
{$endif}

    class function Intersection<T: record>(const A, B: TList<T>): TList<T>;
    class function Difference<T: record>(const A, B: TList<T>): TList<T>;
    class function Union<T: record>(const A, B: TList<T>): TList<T>;

    class function Every<T>(const List: TList<T>; const Predicate: _Predicate<T>): Boolean;

    class function Filter<T>(const List: TList<T>; const Predicate: _Predicate<T>): TList<T>; overload;

    class function Join<T>(const List: TList<T>; const JoinFunc: _Func<T, string>; const Separator: string): string; overload;
    class function Join(const List: TList<string>; const Separator: string): string; overload;

    class function Find<T>(const List: TList<T>; const Predicate: _Predicate<T>): T;
    class function FindOrDefault<T>(const List: TList<T>; const Predicate: _Predicate<T>; const Default: T): T;

    class function Min<T>(const List: TList<T>; const ValueFunc: _Func<T, Integer>): T;
    class function Max<T>(const List: TList<T>; const ValueFunc: _Func<T, Integer>): T;

    class function Uniq<T>(const List: TList<T>): TList<T>;
  end;

implementation

{$ifndef FPC}
uses
  System.Threading;
{$endif}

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

{$ifndef FPC}
class function _.Map<T, S>(const List: TCollection; const MapFunc: _Func<T, S>): TList<S>;
var
  Idx: Integer;
begin
  Result := TList<S>.Create;
  try
    for Idx := 0 to List.Count - 1 do
    begin
      Result.Add(MapFunc(List.Items[Idx] as T));
    end;
  except
    Result.Free;
    raise;
  end;
end;
{$endif}

class function _.Map<T, V, S>(const List: TDictionary<T, V>; const MapFunc: _Func<TPair<T, V>, S>): TList<S>;
var
  Item: TPair<T, V>;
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

  raise EInvalidOpException.Create('No item found');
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

class function _.Join(const List: TList<string>; const Separator: string): string;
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

class function _.Intersection<T>(const A, B: TList<T>): TList<T>;
var
  Item: T;
begin
  Result := TList<T>.Create;
  Result.Capacity := A.Count + B.Count;

  for Item in A do
  begin
    if B.Contains(Item) then
      Result.Add(Item);
  end;
end;

class function _.Difference<T>(const A, B: TList<T>): TList<T>;
var
  Item: T;
begin
  Result := TList<T>.Create;
  Result.Capacity := A.Count + B.Count;

  for Item in A do
  begin
    if not B.Contains(Item) then
      Result.Add(Item);
  end;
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

class function _.Reduce<V,U,T>(const Dic: TDictionary<V, U>; const ReduceFunc: _Func<T, TPair<V, U>, T>; const InitialValue: T): T;
var
  Item: TPair<V, U>;
begin
  Result := InitialValue;

  for Item in Dic do
    Result := ReduceFunc(Result, Item);
end;

class function _.Union<T>(const A, B: TList<T>): TList<T>;
var
  Item: T;
begin
  Result := TList<T>.Create;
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
var
  Item: T;
begin
  Result := TList<T>.Create;
  Result.Capacity := List.Count;
  for Item in List do
  begin
    if not Result.Contains(Item) then
      Result.Add(Item);
  end;
end;

{$ifndef FPC}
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
{$endif}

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
