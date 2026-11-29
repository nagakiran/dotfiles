def print_path: [path(..)|map(if type=="number" then "[]" else tostring end)|join(".")|split(".[]")|join("[]")]|unique|map("."+.)|.[];

# objectify/1 (/1 implies that the function takes one argument??) takes an array of string values as inputs, converts
# numeric values to numbers, and packages the results into an object
# with keys specified by the "headers" array
def objectify(headers):
  # For jq 1.4, replace the following line by: def tonumberq: .;
  def tonumberq: tonumber? // .;
  . as $in
  | reduce range(0; headers|length) as $i ({}; .[headers[$i]] = ($in[$i] | tonumberq) );

def csv2table:
  # For jq 1.4, replace the following line by:  def trim: .;
  def trim: sub("^ +";"") |  sub(" +$";"");
  split("\n") | map( split(",") | map(trim) );

def trimws: gsub(" +";",");

# function arguments are separated by ;
def objectdiff($f1;$f2): 
    reduce ($f1|keys_unsorted[]) as $k ({};
				# If key is found in second file, then put only the diff in response, else put the value of first file in response
        if $f2 | has($k) then 
          if ($f1[$k] | type == "object") and  ($f2[$k] | type == "object") then
            if (objectdiff($f1[$k];$f2[$k]) | length) > 0 then 
              .[$k]=objectdiff($f1[$k];$f2[$k]) else . end 
          elif $f1[$k] != $f2[$k] then .[$k]=$f1[$k] else . end
        else .[$k]=$f1[$k] end);

# Loop through keys in Japanese
def cleanup_keys($f1;$f2):
  reduce ($f1|keys_unsorted[]) as $k ({};
      if $f2 | has($k) then .[$k]=$f1[$k] else . end);

# A - B of json + updatedKeys
# f1 -> updatedFile and  f2 -> baseFile
def find_updated_keys($f1;$f2):
    reduce ($f1|keys_unsorted[]) as $k ({};
        if $f2 | has($k) then 
					# Ensure that $k is an object in base file also 
          # if ($f1[$k] | debug| type == "object" | debug) and ($f2[$k] | debug| type == "object"|debug) then
          if ($f1[$k] | type == "object") and ($f2[$k] | type == "object") then
            if (objectdiff($f1[$k];$f2[$k]) | length) > 0 then 
              .[$k]=find_updated_keys($f1[$k];$f2[$k]) else . end 
          elif $f1[$k] != $f2[$k] then .[$k]=$f1[$k] else . end
        else .[$k]=$f1[$k] end);

# Get the subset of another file with only keys provided in first file
def get_subset_of($f1;$f2):
    reduce ($f1|keys_unsorted[]) as $k ({};
        if $f1[$k] | type == "object" then
          if (get_subset_of($f1[$k];$f2[$k]) | length) > 0 then 
              .[$k]=get_subset_of($f1[$k];$f2[$k]) else . end 
        else .[$k]=$f2[$k] end);

def tsv2csv:
  # For jq 1.4, replace the following line by:  def trim: .;
  def trim: sub(" +";",");
  split("\n") | trim ;

def csv2json:
  csv2table
  | .[0] as $headers
  | reduce (.[1:][] | select(length > 0) ) as $row
      ( []; . + [ $row|objectify($headers) ]);

def roundit: .*100.0|round/100.0;

def nwise($n):
 def _nwise:
   if length <= $n then . else .[0:$n] , (.[$n:]|_nwise) end;
 _nwise;

