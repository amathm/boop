import gleam/erlang/process
import gleam/http/request
import gleam/httpc
import gleam/list
import gleam/string
import mist
import wisp
import wisp/wisp_mist

// Types for our dog breed data structures
pub type DogBreed {
  DogBreed(id: String, breed: String, summary: String)
}

pub fn middleware(
req: wisp.Request,
handle_request: fn(wisp.Request) -> wisp.Response,
) -> wisp.Response {
  // Permit browsers to simulate methods other than GET and POST using the
  // `_method` query parameter.
  let req = wisp.method_override(req)

  // Log information about the request and response.
  use <- wisp.log_request(req)

  // Return a default 500 response if the request handler crashes.
  use <- wisp.rescue_crashes

  // Rewrite HEAD requests to GET requests and return an empty body.
  use req <- wisp.handle_head(req)

  // Known-header based CSRF protection for non-HEAD/GET requests
  use req <- wisp.csrf_known_header_protection(req)

  // Handle the request!
  handle_request(req)
}

// Function to get a hardcoded list of dog breeds (simplified for demo)
pub fn get_dog_breeds() -> List(DogBreed) {
  [
    DogBreed("1", "affenpinscher", "The Affenpinscher is a terrier-like toy Pinscher breed of dog."),
    DogBreed("2", "african", "The African dog is known for its hunting abilities and loyalty."),
    DogBreed("3", "airedale", "The Airedale Terrier is a dog breed of the terrier type that originated in the valley of the River Aire."),
    DogBreed("4", "akita", "The Akita is a large spitz breed of dog originating from the mountainous regions of northern Japan."),
    DogBreed("5", "appenzeller", "The Appenzeller Sennenhund is a medium-size breed of dog, one of the four regional breeds of Sennenhund-type dogs from Switzerland."),
    DogBreed("6", "australian", "Australian breeds include various shepherd and cattle dogs known for their intelligence."),
    DogBreed("7", "basenji", "The Basenji is a breed of hunting dog. It was bred from stock that originated in central Africa."),
    DogBreed("8", "beagle", "The Beagle is a breed of small hound that is similar in appearance to the much larger foxhound."),
    DogBreed("9", "bluetick", "The Bluetick Coonhound is a breed of coonhound originating in the United States."),
    DogBreed("10", "borzoi", "The Borzoi is a Russian sighthound hunting breed."),
    DogBreed("11", "bouvier", "The Bouvier des Flandres is a herding dog breed originating in Flanders, Belgium."),
    DogBreed("12", "boxer", "The Boxer is a medium to large, short-haired breed of dog, developed in Germany."),
    DogBreed("13", "brabancon", "The Petit Brabancon is a breed of toy dog, native to Belgium."),
    DogBreed("14", "briard", "The Briard is a breed of dog; one of many breeds of herding dog."),
    DogBreed("15", "bulldog", "The Bulldog is a medium-sized breed of dog commonly referred to as the English Bulldog or British Bulldog."),
    DogBreed("16", "bullterrier", "The Bull Terrier is a breed of dog in the terrier family."),
    DogBreed("17", "cairn", "The Cairn Terrier is one of the oldest terrier breeds, originating in the Scottish Highlands."),
    DogBreed("18", "chihuahua", "The Chihuahua is the world's smallest breed of dog and is named after the state of Chihuahua in Mexico."),
    DogBreed("19", "chow", "The Chow Chow is a dog breed originally from northern China."),
    DogBreed("20", "clumber", "The Clumber Spaniel is a breed of dog of the spaniel type, developed in the United Kingdom."),
    DogBreed("21", "cockapoo", "The Cockapoo is a dog crossbreed bred from a Cocker Spaniel and a Poodle."),
    DogBreed("22", "collie", "The Collie is a distinctive type of herding dog, including many related landraces and standardized breeds."),
    DogBreed("23", "coonhound", "Coonhounds are a type of scent hound, a member of the hound group."),
    DogBreed("24", "corgi", "The Pembroke Welsh Corgi is a cattle herding dog breed that originated in Pembrokeshire, Wales."),
    DogBreed("25", "cotondetulear", "The Coton de Tuléar is a breed of small dog named for the city of Tuléar in Madagascar."),
    DogBreed("26", "dachshund", "The Dachshund, also known as the wiener dog, badger dog, or sausage dog, is a long-bodied, short-legged hound-type dog breed."),
    DogBreed("27", "dalmatian", "The Dalmatian is a breed of medium-sized dog, noted for its unique white coat marked with black or brown-colored spots."),
    DogBreed("28", "dane", "The Great Dane is a German breed of domestic dog known for its giant size."),
    DogBreed("29", "deerhound", "The Scottish Deerhound, or simply the Deerhound, is a large breed of hound, once bred to hunt the red deer by coursing."),
    DogBreed("30", "dingo", "The dingo is a type of feral dog native to Australia."),
    DogBreed("31", "doberman", "The Dobermann, or Doberman Pinscher in the United States and Canada, is a medium-large breed of domestic dog."),
    DogBreed("32", "elkhound", "The Norwegian Elkhound is one of the Northern Spitz-type breed of dog and is the National Dog of Norway."),
    DogBreed("33", "entlebucher", "The Entlebucher Mountain Dog or Entlebucher Sennenhund is a medium-sized herding dog, it is the smallest of the four regional breeds."),
    DogBreed("34", "eskimo", "American Eskimo Dogs are a breed of companion dog, originating in Germany."),
    DogBreed("35", "finnish", "Finnish breeds include the Finnish Lapphund and Finnish Spitz, known for their cold weather adaptation."),
    DogBreed("36", "frise", "The Bichon Frise is a breed of dog of the bichon type."),
    DogBreed("37", "germanshepherd", "The German Shepherd is a breed of medium to large-sized working dog that originated in Germany."),
    DogBreed("38", "giant", "Giant breeds include various large dogs like Great Danes and Irish Wolfhounds."),
    DogBreed("39", "golden", "The Golden Retriever is a medium-large gun dog that was bred to retrieve shot waterfowl."),
    DogBreed("40", "gordon", "The Gordon Setter is a large breed of dog, a member of the setter family."),
    DogBreed("41", "greyhound", "The Greyhound is a breed of dog, a sighthound which has been bred for coursing game and greyhound racing."),
    DogBreed("42", "groenendael", "The Belgian Shepherd, also known as the Belgian Sheepdog, is a breed of medium-sized herding dog from Belgium."),
    DogBreed("43", "havanese", "The Havanese is the national dog of Cuba and the country's only native breed."),
    DogBreed("44", "hound", "Hounds are a group of breeds used for hunting and tracking."),
    DogBreed("45", "husky", "The Siberian Husky is a medium-sized working sled dog breed."),
    DogBreed("46", "keeshond", "The Keeshond is a medium-sized dog with a plush, two-layer coat of silver and black fur."),
    DogBreed("47", "kelpie", "The Australian Kelpie is a sheep dog capable of mustering and droving with little or no guidance."),
    DogBreed("48", "komondor", "The Komondor is a large, white-colored Hungarian breed of livestock guardian dog."),
    DogBreed("49", "kuvasz", "The Kuvasz is a breed of livestock guardian dog from Hungary."),
    DogBreed("50", "labrador", "The Labrador Retriever is a medium-large breed of retriever-gun dog.")
  ]
}

// Function to fetch a random dog image for a specific breed
pub fn fetch_dog_image(breed_name: String) -> Result(String, String) {
  let normalized_breed = string.lowercase(breed_name)
  let url = "https://dog.ceo/api/breed/" <> normalized_breed <> "/images/random"
  
  case request.to(url) {
    Ok(req) -> {
      case httpc.send(req) {
        Ok(resp) -> {
          // Simple string parsing instead of JSON decoder for now
          case string.contains(resp.body, "\"message\":") {
            True -> {
              // Extract URL from JSON manually
              let parts = string.split(resp.body, "\"message\":\"")
              case parts {
                [_, rest] -> {
                  let url_parts = string.split(rest, "\"")
                  case url_parts {
                    [image_url, ..] -> Ok(image_url)
                    _ -> Error("Could not parse image URL")
                  }
                }
                _ -> Error("Invalid JSON structure")
              }
            }
            False -> Error("No image URL found in response")
          }
        }
        Error(_) -> Error("Failed to fetch image from API")
      }
    }
    Error(_) -> Error("Invalid URL")
  }
}

// Function to generate the HTML for the breed selection page
pub fn generate_breed_selection_html(breeds: List(DogBreed)) -> String {
  let breed_options = list.map(breeds, fn(breed) {
    "<option value=\"" <> breed.breed <> "\">" <> breed.breed <> "</option>"
  })
  |> string.join("")
  
  "<!DOCTYPE html>
<html>
<head>
    <title>Dog Breed Explorer</title>
    <style>
        body { font-family: Arial, sans-serif; max-width: 800px; margin: 0 auto; padding: 20px; }
        select { padding: 10px; font-size: 16px; margin: 10px 0; }
        button { padding: 10px 20px; font-size: 16px; background: #007bff; color: white; border: none; cursor: pointer; }
        button:hover { background: #0056b3; }
        .breed-info { margin-top: 20px; padding: 20px; border: 1px solid #ddd; border-radius: 5px; }
        .breed-image { max-width: 100%; height: auto; margin: 20px 0; }
    </style>
</head>
<body>
    <h1>Dog Breed Explorer</h1>
    <form action=\"/breed\" method=\"GET\">
        <label for=\"breed\">Select a dog breed:</label><br>
        <select name=\"breed\" id=\"breed\" required>
            <option value=\"\">Choose a breed...</option>
            " <> breed_options <> "
        </select><br>
        <button type=\"submit\">Show Breed Info</button>
    </form>
</body>
</html>"
}

// Function to generate HTML for a specific breed with image and description
pub fn generate_breed_info_html(breed: DogBreed, image_url: Result(String, String)) -> String {
  let image_html = case image_url {
    Ok(url) -> "<img src=\"" <> url <> "\" alt=\"" <> breed.breed <> "\" class=\"breed-image\">"
    Error(_) -> "<p>Could not load image for this breed.</p>"
  }
  
  "<!DOCTYPE html>
<html>
<head>
    <title>" <> breed.breed <> " - Dog Breed Explorer</title>
    <style>
        body { font-family: Arial, sans-serif; max-width: 800px; margin: 0 auto; padding: 20px; }
        .breed-info { margin-top: 20px; padding: 20px; border: 1px solid #ddd; border-radius: 5px; }
        .breed-image { max-width: 100%; height: auto; margin: 20px 0; border-radius: 10px; }
        .back-link { display: inline-block; padding: 10px 20px; background: #28a745; color: white; text-decoration: none; border-radius: 5px; margin-bottom: 20px; }
        .back-link:hover { background: #1e7e34; }
        h1 { color: #333; }
        p { line-height: 1.6; color: #666; }
    </style>
</head>
<body>
    <a href=\"/\" class=\"back-link\">← Back to Breed Selection</a>
    <div class=\"breed-info\">
        <h1>" <> breed.breed <> "</h1>
        " <> image_html <> "
        <h3>About this breed:</h3>
        <p>" <> breed.summary <> "</p>
    </div>
</body>
</html>"
}

pub fn handle_request(req: wisp.Request) -> wisp.Response {
  // Apply the middleware stack for this request/response.
  use _req <- middleware(req)

  case wisp.path_segments(req) {
    [] -> {
      // Home page - show breed selection
      let breeds = get_dog_breeds()
      let html = generate_breed_selection_html(breeds)
      wisp.html_response(html, 200)
    }
    ["breed"] -> {
      // Breed info page
      let query = wisp.get_query(req)
      case list.find(query, fn(param) { param.0 == "breed" }) {
        Ok(#(_, breed_name)) if breed_name != "" -> {
          let breeds = get_dog_breeds()
          case list.find(breeds, fn(b) { b.breed == breed_name }) {
            Ok(breed) -> {
              let image_result = fetch_dog_image(breed_name)
              let html = generate_breed_info_html(breed, image_result)
              wisp.html_response(html, 200)
            }
            Error(_) -> {
              let error_html = "<h1>Breed Not Found</h1><p>The selected breed was not found.</p><a href=\"/\">Go back</a>"
              wisp.html_response(error_html, 404)
            }
          }
        }
        _ -> {
          let error_html = "<h1>No Breed Selected</h1><p>Please select a breed.</p><a href=\"/\">Go back</a>"
          wisp.html_response(error_html, 400)
        }
      }
    }
    _ -> {
      // 404 for unknown paths
      let error_html = "<h1>Page Not Found</h1><p>The requested page was not found.</p><a href=\"/\">Go home</a>"
      wisp.html_response(error_html, 404)
    }
  }
}

pub fn main() {
  // This sets the logger to print INFO level logs, and other sensible defaults
  // for a web application.
  wisp.configure_logger()

  // Here we generate a secret key, but in a real application you would want to
  // load this from somewhere so that it is not regenerated on every restart.
  let secret_key_base = wisp.random_string(64)

  // Start the Mist web server.
  let assert Ok(_) =
  wisp_mist.handler(handle_request, secret_key_base)
  |> mist.new
  |> mist.port(8000)
  |> mist.start

  // The web server runs in new Erlang process, so put this one to sleep while
  // it works concurrently.
  process.sleep_forever()
}