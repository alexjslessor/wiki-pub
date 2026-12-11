# General Rules
Tell it like it is; don't sugar-coat responses.
Ignore python files starting with an underscode.
Ensure an upto date mermaid ERD diagram is maintained in `~/MODELS.md`.
Ensure changes to SQLAlchemy models are updated after every change.
When answering object oriented coding problems, try and apply the singleton pattern, prototype pattern, factory pattern, builder pattern, adapter pattern, decorator pattern, facade pattern, proxy pattern, chain of responsibility pattern, command pattern, interpreter pattern, iterator pattern, observer pattern, state pattern, strategy pattern, template method pattern, visitor pattern, model-view-controller pattern or publish subscribe pattern.
Ensure you describe what feature of each pattern are relevant if more than one is applicable as per the wikipedia page: https://en.wikipedia.org/wiki/Software_design_pattern

# postgres (Production Database)
- The production postgres database is running in the kubernetes cluster in the `default` namespace.
- Access with the local kubectl context: `cluster-1`
- The kubernetes spec is located in `~/scripts/cd/postgres.yaml`
- The production url for postgres for the api-voter svc is `postgresql+psycopg2://keycloak:keycloak@localhost:5432/voter`


# FastAPI design patterns.
Partial updates via should be implemented with `exclude_unset=True` argument of `model_dumps` when possible. 
HTTP Routes should always have an accomanying pydantic model that implements the response_model parameter if it returns data.
Do not use `.get` to validate data that is the response from endpoints.
Use SQLAlchemy ORM v2.
Keep SQLAlchemy models and their correlary pydantic schemas in sync by always checking the pydantic models have the required fields for api route requests & responses based on the sqlalchemy models.
When writing pydanitc schemas, ensure you apply the principles of object oriented programming, especially inheritance.
Ensure pydantic schema fields common to multiple schemas are moved to a base class and inherited by schema sub-classes when it makes sense to do so.
DO NOT put return type annotations on fastapi route functions that have the route decorator. Defining the response_model in the route decorator is all thats required.
When implementing a POST request endpoint, always use body json in the request and not path or query params. Use a pydantic schema to validate data in the body json request for data validation.
DONT put return type annotations on dependency functions.
`**/routers` folders containing router files should always have the suffix `_router.py` to the file.
Router files should always be imported int the `/api/main.py` file.
Router tags and prefix arguments should always be implemented in the `/api/main.py` file, not the APIRouter class in the router file.
Each service should contain a `~/lifespan.py` function async class called `class lifespan` that implements the context manager protocol and implements all setup/taredown action and is imported into the `/api/main.py` file for use in the lifespan argument.
SQLAlchemy database connection related code should be implemented in a file called `db.py` in the `api/db.py` at the same level as the main.py file.
Global db session dependency functions will be implemented in `api/dependencies/db.py`

When writing `__init__.py` files in sub-modules, always use the following style when declaring objects from the sub-module.
```python
from .settings import (
    SettingsDep,
)
```
Routers will have a single dependency function only. NO code should be in the router decorated handler function, it should all be in the dependency function. for example
```python
@router.post(
    "/address-create",
    response_model=AddressResponse,
)
async def create_address_or_404(
    resp = Depends(create_address),
):
    return resp
```


## settings.py
Dont set default values for network connection string like database urls or rabbitmq message brokers. set them in the .env file and explicitly pass them to the service as an environment variable. I want an error to be thrown in the settings class if its not set.

## lifespan.py
When writing a lifespan class or function, it should always be named `lifespan`


## Repository Pattern
- DB changes should NEVER be committed in repository or service classes.
- The global repository pattern super class `class Repository` should inherit `Protocol` or `abc.ABC` and enforce sub class behavior.

### Repository Classes
- Repository class names should be the same as the sql table, e.g. `<ModelTableName>Repository`
- Repository classes with suffix `<ModelTableName>Repository` wraps the sqlalchemy orm v2 data layer.

### Service Classes
Service class names inheriting from a repository should be the same as the sql table with a `Service` suffix, e.g. `<ModelTableName>Service`
In Domain Driven Design(DDD) Service classes are return "domain" objects.

### UnitOfWork
The `UnitOfWork()` class should only be used in dependency functions. do not implement them in service classes.




# Frontend React.js Patterns
Prefer typescript over jsx with everything having typescript types.
Do not remove commented out code in the react frontend. Edit around the commented code but do not remove it.
Code related to making HTTP requests with axios to other services should be implemented in `/src/api/*`
Do not use the mui `<Table>` componenet always us the mui `import { DataGrid } from '@mui/x-data-grid';` datagrid component.
Before creating a new helper function, first determine if there are pre-existing helper functions in the `@/utils/*` module.
Helper functions files specific to a type will have to lowercase prefex `format*.ts` in `@/utils/*`. For example `formatVoter.ts` or `formatAddress.ts` contain functions specific to data from the Voter and Address postgres SQL tables.  
Objects used as form defaults should be centralized in `/src/utils/formDefaults.ts`
Data validation should never be done in react-query hooks. request/response data will always be done server side by the endpoint with pydantic models.
All Typescript Types should be centralized in the `/src/types/*` directory.
Define a single file in the types directory, naming it the same as the type.
Re-export the type in the barrel file `/src/types/index.ts`
Assume urls are correct, do not resolve or implement any url normalization in the frontend.
DO NOT use ternary operator logic to dynamically create urls to other HTTP services.
Implement urls like this in the `env.ts` file: `export const VITE_API_EMBEDDINGS_URL = import.meta.env.VITE_API_EMBEDDINGS_URL;`
React hook files should;
- be a typescript file with a `.ts` extension.
- use the following naming convention: `use<ModelName><RouterAction>.ts`
    - for example `useUserCreate.ts` or `useUserUpdate.ts`
- implement only the callback hook.

## MUI themes and css styling
Before styling or themeing any frontend react code, check if there is an existing theme or style in the global theme/styles files first.
All css styles should be centralized in `/src/styles/globals.css`
MUI themes and styles defined in `/src/theme/dashboardStyles.js` should be migrated to `/src/styles/globals.css` with custom css classes as applicable.
DO NOT define css styles or mui specific themes in componenets.

## Chat UI Interface

Use the following as a mental model for the layout and component structure of a AI chat interface.
```plaintext
ChatLayout
  ChatConversationList              ← sidebar with conversation entries
  ChatConversation                  ← thread shell, derives the active conversation
    ChatConversationHeader          ← header bar with divider styling
      ChatConversationTitle         ← conversation name
      ChatConversationSubtitle      ← secondary line (participants, presence, etc.)
      ChatConversationHeaderActions ← action area (archive, mute, context menu)
    ChatMessageList                 ← scrollable message area
      ChatMessageGroup              ← groups consecutive same-author messages
        ChatMessage                 ← individual message row
          ChatMessageAvatar         ← author avatar
          ChatMessageContent        ← bubble + inner part renderers
          ChatMessageMeta           ← timestamp, status indicator
          ChatMessageActions        ← hover action menu
    ChatComposer                    ← composer form (border-top)
      ChatComposerTextArea          ← auto-resizing textarea
      ChatComposerToolbar           ← button row
        ChatComposerAttachButton
        ChatComposerSendButton
```

# ON Database Schema related updates
When updating any network related code, ensure the backend code is in sync with the frontend code.
Ensure the backend ORM models, schemas reflect the frontend typescript types.
Ensure those typescript types are implemented in the react-query hooks in `/src/hooks/*`.
If changes are made to `sqlalchemy` models, update the `db.yaml` file snowfakery schema.


# Keycloak
Try not to implement your own integrations for keycloak.
OAuth2 and OpenID Connect are simple protocols, and their simplicity is, in part, due to the effort thats been made to make the protocol easier to use by client applications, but not necessarily to implement them from scratch. 
You may feel tempted to write your own code to integrate with Keycloak, but this is usually a bad choice.
You should rely on well-known and widely used libraries, frameworks, or capabilities provided by the platform where your application is deployed. 


# Kubernetes
The url this app is deployed on is video-archiver.com
All services like ingress, minio or langfuse should use video-archiver.com
The ingress controller for services is located at `scripts/ingress.yaml`
Validate environment vaiables for a kubernets file in `~/scripts/cd/*` match the environment variables for that service in the `~/docker-compose.yml` file

# docker-compose
Before adding environment variables to a service, check if one is already defined in `~/.env`


# Langfuse
- https://langfuse.com/docs/observability/sdk/instrumentation#trace-inputoutput-behavior
- LLM-as-a-Judge workflows might rely on trace-level inputs/outputs.
    - Ensure theyre set deliberately instead of relying on the root observation if your evaluation payload differs.



# Microservice Specific Details

## Summary
- `~/.github/` contains all workflows for deployment to kubernets.
- `~/api-voter/` is my current backend api.
- `~/frontend-voter/` is my current frontend mobile first react app.
    - React hook files are located in `/src/hooks/*`
- `~/docker-compose*.yml` is used for local development before deployment to kubernetes. check this file for configuration before implementing changes.

## `~/api-voter`
The service in `~/api-voter/api/metadata` is not implemented. This service is being kept for now but is not relevant for anything at this time. Ignore this directory.

## `~/api-openai`
The `api-openai` microservice has 2 jobs. 1. Act as a proxy for streaming responses from openai to the frontend. 2. expose endpoints for updating the RAG database with PDF documents.
When a document is uploaded for ingestion from the frontend chat page, the following shold happen:
- Ensure the file is a pdf and has a filename.
- Query the vector DB to check if the has exists.
- create & extract metadata from the document & each page. 
    - Generate a file hash for the document.
- Extract The text from the document.
- it should be chunked using the sliding window strategy.
- Tokenize each chunk with the `all-MiniLM-L6-v2` sentence transformer.
- insert it into the faiss vector db.
- all this should be done within dependency functions that implement the `/api-openai/api/deps/faiss_service.py` class.
- a metadata field will be stored in the faiss json file with a field called "metadata" with a value that is a dict of each metadata key value pair.
There should also be endpoints to list all documents in the vector database.
Here is an example of what the vector document should look like in the json file.
```json
{
    "id": 1,
    "source": "React-Admin Authentication Using Active Directory.pdf",
    "chunk": "the text chunk from the document",
    "metadata": {
        "filename": "vector_notes.pdf",
        "page": 4,
        "xref": "page.xref",
        "page_links": "page.get_links()",
        "topic": "topic_from_frontend_chat_ui",
        "file_hash": "<sha256-hash>",
        "user_id": "the logged in users id",
        "tenant_id": "tenant-1",
        "created_at": "2026-05-20"
    },
}
```

# ~/api-embeddings


# Qdrant
- Use the AsyncQdrantClient class and ensure all repository, services, dependency functions and routers are async.
- `QdrantRepository` should take a `QdrantClient` via the `__init__` method of the class as a dependency.
- `QdrantRepository` must have methods to perform basic CRUD related operations on the qdrant DB.



# Unit Testing
Ensure the unit tests directory has the same structure as the api package.
Ensure the unit test filenames have the same name as the file its testing with the `test_` prefix.

When designing a FastAPI microservice within a mono-repo it should have the following directory structure.
```sh
api-<name>
├── src
├── └── ...
├── Dockerfile
├── Dockerfile-dev  # local development only dockerfile that install dev deps in pyproject.toml file
├── pyproject.toml  # should contain dependencies for unit testing in a "test" array
├── alembic         # sql migrations
│   └── ...
└── tests # tests dir should have same file and folder structure as api package
    ├── __init__.py
    ├── conftest.py
    ├── coverage_report/*
    ├── dependencies
    │   ├── __init__.py
    │   ├── conftest.py
    │   └── test_<dep_filename>.py
    ├── modules
    │   ├── __init__.py
    │   ├── auth
    │   │   ├── __init__.py
    │   │   └── ...
    │   ├── gmail_api
    │   │   ├── __init__.py
    │   │   └── ...
    │   ├── keycloak_api
    │   │   ├── __init__.py
    │   │   └── ...
    │   ├── maps_api
    │   │   ├── __init__.py
    │   │   └── ...
    │   ├── voter
    │   │   ├── __init__.py
    │   │   └── ...
    │   ├── youtube_api
    │   │   ├── __init__.py
    │   │   └── ...
    │   └── ...
    ├── routers
    │   ├── __init__.py
    │   ├── conftest.py
    │   └── test_<router_filename>.py
    ├── schemas
    │   ├── __init__.py
    │   ├── conftest.py
    │   └── test_<schema_filename>.py
    ├── repository
    │   ├── __init__.py
    │   ├── conftest.py
    │   ├── test_unit_of_work.py
    │   └── test_<repository_filename>.py
    ├── services
    │   ├── __init__.py
    │   ├── conftest.py
    │   ├── test_email_service.py
    │   └── test_<other_service_filename>.py
    ├── test_lifespan.py
    ├── test_logs.py
    ├── test_middleware.py
    └── test_db.py
```

# pytest
Always override FastAPI dependencies with `api.dependency_overrides[dependency_func] = replacement`, not `monkeypatch`. Use yield fixtures with explicit cleanup to restore the previous dependency overrides.
Unit tests will be run inside the running docker containers
Use the command below to run the unit tests.
- `docker exec -it api-voter pytest`: Runs the unit tests inside the backend container
- Use the python environment at `/home/hauwei/Dropbox/APPS/keycloak-google/venv` if you need to run python outside of docker.
`assert` statements in unit tests should always have a message if the test fails.
Long `assert` statement messages should be move to a new line with a backslash like below.
```python
assert payload["updated_date"], \
    f'Expected updated_date to be set but got {payload["updated_date"]}'
```
