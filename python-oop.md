

# Protocols
- https://youtu.be/dryNwWvSd4M?list=PLULrc-W8Zhe4&t=342
- Are an alternative to `abc` that work slightly differently.
- Unlike `abc` inheritance is not necessary.
- `Protocol` relies on duck-typing.
- Can use `Protocol` as a type.
- `Protocol` can be a good alternative to `abc` when using functional programming.

```python
from typing import Protocol, Any, Optional
import datetime

class SagemakerEndpointClientProtocol(Protocol):

    def invoke_endpoint(
        self, 
        EndpointName: str,
        Body: str,
        ContentType: str = "application/json",
        Accept: str = "application/json"
    ):
        ...

class SfnClientProtocol(Protocol):
    def start_execution(self, stateMachineArn: str, input: str) -> dict:
        ...
```

# Metaclass
Use **metaclasses** if you need to 

1. **dynamically alter or extend class definitions** at runtime 
    - e.g., ORM frameworks like SQLAlchemy

- Use cases include;
    - enum, logging, interface checking, automatic delegation, automatic property creation, proxies, frameworks, and automatic resource locking/synchronization.
- **metaclass** is a class **for creating classes**. 
  - Controls the **creation and behavior of classes** (not instances).
- When a class is defined, __Python uses its **metaclass** to create it__. 
  - You can customize this process by overriding special methods like `__new__` or `__init__` in the metaclass.  
- Allows customization of class creation (e.g., adding methods or attributes).  
- Enables dynamic class modifications at runtime.  
- Powerful for frameworks and libraries requiring dynamic behavior.  
- Metaclasses inherit from type.
- **Key Point**: 
  - Metaclasses allow **modifying or extending class definitions dynamically** before they are instantiated.  
  - Controls how classes are created.


# abc.ABC (Abstract Base Class) 
- https://youtu.be/dryNwWvSd4M?list=PLULrc-W8Zhe4&t=342
- Cannot be instantiated. 
  - Classes can only inherit from an abstract class.
- The **`abc`** module and **metaclasses** are advanced features related to class definitions and inheritance.
    - but serve different purposes 
    - and operate at different levels of abstraction.  
- specifically designed for defining abstract interfaces, 
    - enforces that methods must be implemented in subclasses 
    - creating type hierarchies
    - Ensures a consistent interface
- Useful for defining APIs or contracts for subclasses.
- Abstract methods are declared using the `@abstractmethod` decorator inside a class derived from `abc.ABC`. 
- Subclasses must implement these methods; otherwise, they cannot be instantiated.  
- Use Abstract Classes to Eliminate Redundant Code.
- Subclassing and inheritance allow you to omit some code from a new class instead of retaining it. 
- Learn how to eliminate redundant methods and data in a set of existing classes by factoring the code for them into a common superclass.
  - Such a class is called an abstract class to indicate that it captures the common features and behavior of a set of related classes. 
  - An abstract class is not normally instantiated in client applications. 
  - Its subclasses are called concrete classes to indicate that they are the classes actually used to create objects in client applications. 
  - Both categories of classes are in turn distinguished from interfaces 
    - (see Chapter 5, “Interfaces, Implementations, and Polymorphism”), which simply specify the methods of a given class or set of classes without any 

1. The objects of an abstract class cannot be created by PVM.
2. It is not mandatory to declare all the methods as abstract in an abstract class.
3. The class must be abstract if there is any abstract method in a class.
4. Defining the abstract methods of an abstract class must be in its child class/subclass.
5. If any abstract class is inherited which have abstract method, then either implementation of the method or making this class abstract must be provided.
6. An abstract class can have abstract method and concrete method.

```python
import abc

class AbstractClassName(abc.ABC):

    @abc.abstractmethod
    def abstract_method(self):
        pass

    def concrete_method(self):
        pass
```

Their current form in AbstractBag is appropriate for unordered collections, but most collection classes are likely to be linear rather than unordered.

Note that the classes trend from the more general to the more specific in character, as your eyes move down through the hierarchy. 

Now when a new collection type, such as ListInterface, comes along, you can create an abstract class for it, place that under 
AbstractCollection, and begin with some data and methods ready to hand. The concrete 
implementations of lists would then go under the abstract list class.

To create the AbstractCollection class, you copy code as usual from another module, in this case, AbstractBag. 
You can now perform the following steps:
  - You then remove the `isEmpty`, `__len__`, count and `__add__` methods from AbstractBag. 
  - The implementation of AbstractCollection and the modification of AbstractBag are left 

## Sub Class
- Two classes can be related as subclass and superclass. 
  - A `subclass` generally is a `more specialized version` of its `superclass`. 
  - The `superclass` `is` also called the `parent` of its `subclasses`.
- A `subclass inherits all the methods and variables from its parent class`, as well as any of its ancestor classes. 
- Inheritance allows two classes a subclass and a superclass to share data and methods, thus eliminating potential redundancy.
- A `subclass specializes the behavior of its superclass` by `modifying` its methods or `adding` new `methods`.
- A class can `call` a method in its `superclass` by using the `superclass name` as a `prefix` to the `method`.
- An `abstract class` serves as a `repository of data` and `methods` that are __`common`__ to a set of `other classes`. 
- If these other classes are `not abstract`, they `are` called `concrete classes`.
- `Abstract classes` are `not instantiated`.
- Python includes all classes in a hierarchy, with the object class as the topmost parent class.
- The methods with more general behavior should generally be located further up in a class hierarchy.


## Examples

```python
from abc import ABC, abstractmethod

class Animal(ABC):  # Abstract base class
    @abstractmethod
    def make_sound(self):
        pass

class Dog(Animal):
    def make_sound(self):
        return "Bark"

dog = Dog()  # Allowed because `make_sound` is implemented
print(dog.make_sound())  # Output: Bark
cat = Animal()  # Error: Cannot instantiate abstract class
```

__AWS S3 Buckets Class__

```python
import boto3
from botocore.exceptions import (
    NoCredentialsError, 
    PartialCredentialsError, 
    ClientError
)
import logging
import abc
import io
import json
import pathlib
import zipfile
import os.path
import logging
# from PIL import Image as PILImage
from tempfile import NamedTemporaryFile
from typing import Generator, Any
# from pandas import DataFrame
# from boto3.s3.transfer import TransferConfig
# s3_config = TransferConfig(max_concurrency=2)

logger = logging.getLogger('boto3')

class S3BaseMeta(abc.ABC):

    @abc.abstractmethod
    def create_bucket(self):
        raise NotImplementedError

    @abc.abstractmethod
    def delete_bucket(self):
        raise NotImplementedError

    @abc.abstractmethod
    def upload_object(self, key: str, body: bytes):
        raise NotImplementedError

    @abc.abstractmethod
    def delete_object(self, key: str):
        raise NotImplementedError

    @abc.abstractmethod
    def filter_by_prefix(self, prefix: str):
        raise NotImplementedError

    @abc.abstractmethod
    def key_exists(self, key: str, bucket_name: str) -> bool:
        raise NotImplementedError


class S3Client(S3BaseMeta):
    def __init__(self, bucket_name: str, client: boto3.client):
        self._bucket_name = bucket_name
        self._client = client

    def __repr__(self):
        return self.bucket_name

    @property
    def bucket_name(self) -> str:
        return self._bucket_name

    @property
    def client(self) -> boto3.client:
        return self._client

    def create_bucket(self):
        """Create an S3 bucket in a specified region

        :return: True if bucket created, else False
        """
        try:
            self._client.create_bucket(Bucket=self.bucket_name)
            return True
        except ClientError as e:
            logger.error(f"Bucket not created: {e!s}")
            return False
        except Exception as e:
            logger.error(f"Unknown Error::Bucket not created: {e!s}")
            return False

    def delete_bucket(self) -> bool:
        """Delete an S3 bucket

        :param bucket_name: Name of bucket to delete
        :return: True if bucket deleted, else raise
        """
        try:
            self.client.delete_bucket(Bucket=self.bucket_name)
            return True
        except ClientError as e:
            logger.error(f"Bucket not deleted: {e!s}")
            return False
        except Exception as e:
            logger.error(f"Unknown Error::Bucket not deleted: {e!s}")
            return False

    def upload_object(
        self, 
        key: str, 
        body: bytes
    ) -> str:
        '''Upload a local file or file bytes to an S3 bucket
        
        Example:

            `upload_to_s3('dir1/dir2/train_data.csv', 'local_file_path | bytes')`

        Docs
            - {'ResponseMetadata': {'RequestId': '4llDm', 'HTTPStatusCode': 200, 'HTTPHeaders': {'etag': '"902"', 'last-modified': 'Sun, 26 May 2024 20:47:05 GMT', 'x-amzn-requestid': '4llDmUVa'}, 'RetryAttempts': 0}, 'ETag': '"9001f72"'}
            - https://boto3.amazonaws.com/v1/documentation/api/latest/reference/services/s3/client/put_object.html
        '''
        try:
            result = self.client.put_object(
                Bucket=self.bucket_name, 
                Key=key, 
                Body=body
            )
            logger.info(f'{result!s}')
            return f's3://{self.bucket_name}/{key!s}'
        except Exception as err:
            logger.warning(f'{err}')
            raise Exception(err)

    def delete_object(self, key: str) -> bool:
        """Delete one object from an S3 bucket by key

        Args:
            key (str): The key of the object to delete

        Returns:
            bool: True if the object was deleted, False otherwise
        """
        try:
            resp = self.client.delete_object(Bucket=self.bucket_name, Key=key)
            logger.debug(f'{resp!s}')
            return True
        except Exception as e:
            logger.error(f'Error deleting object: {e!s}')
            return False

    def filter_by_prefix(self, prefix: str) -> list[str]:
        """List all objects in an S3 bucket with a given prefix

        Args:
            prefix (str): The prefix to filter by

        Returns:
            list[str]: A list of keys of objects with the given prefix
        """
        objs = self._client.list_objects(
            Bucket=self._bucket_name, 
            Prefix=prefix
        )
        file_list = []
        for item in objs['Contents']:
            key = item['Key']

        data = self._client.get_object(Bucket=self.bucket_name, Key=key)
        contents = data['Body'].read()
        file_list.append(contents.decode('utf-8'))
        return file_list

    def key_exists(self, key: str) -> bool:
        """Check if a key exists in an S3 bucket

        Args:
            key (str): The key to check for

        Returns:
            bool: True if the key exists, False otherwise
        """
        logger.debug(f'bucket: {self.bucket_name} -> key: {key}')
        try:
            obj = self._client.head_object(Bucket=self.bucket_name, Key=key)
            logger.info(f'key exists: {obj}')
            return True
        except (ClientError, Exception):
            logger.info(f'Key {key} does"nt exist in bucket {self.bucket_name}')
            return False


class S3Resource(S3BaseMeta):
    '''Uses the boto3 resource API
        - https://boto3.amazonaws.com/v1/documentation/api/latest/guide/resources.html
    '''
    def __init__(self, bucket_name: str, client: boto3.resource):
        self._bucket_name = bucket_name
        self._conn = client

    def __repr__(self):
        return self._bucket_name

    @property
    def bucket_name(self) -> str:
        return self._bucket_name

    @property
    def get_client(self) -> boto3.resource:
        return self._conn

    # TODO: change to orjson
    @staticmethod
    def to_json(response: dict[str, Any]) -> bytes:
        '''Convert response of type dict to json bytes'''
        return json.dumps(response).encode('utf-8')

    def _yield_files(self) -> Generator:
        bucket = self._conn.Bucket(self._bucket_name)
        for bucket_obj in bucket.objects.all():
            yield bucket_obj.key

    def list_files(self) -> list[str]:
        f_list = []
        for bucket_obj in self._yield_files():
            f_list.append(bucket_obj)
        return f_list

    def list_buckets(self) -> list[str]:
        try:
            return [bucket.name for bucket in self._conn.buckets.all()]
        except Exception as err:
            logger.error(f'Error: {err}')
            raise Exception(err)

    @staticmethod
    def create_bucket(
        bucket_name: str, 
        region: str | None = None
    ):
        """Create S3 bucket in specified region with resource interface
            - https://boto3.amazonaws.com/v1/documentation/api/latest/reference/services/s3/client/create_bucket.html

        :param bucket_name: Bucket to create
        :param region: String region to create bucket in, e.g., 'us-west-2'
        :return: True if bucket created, else False
        """
        try:
            conn = boto3.resource('s3')
        except ClientError as e:
            raise
        else:
            if region is None:
                result = conn.meta.client.create_bucket(
                    Bucket=bucket_name
                )
                logger.debug(result)
            else:
                result = conn.meta.client.create_bucket(
                    Bucket=bucket_name, 
                    CreateBucketConfiguration={
                        'LocationConstraint': region,
                    }
                )
                logger.debug(result)
            return bucket_name

    @staticmethod
    def delete_bucket(bucket_name: str):
        """Delete an S3 bucket

        :param bucket_name: Name of bucket to delete
        :return: True if bucket deleted, else raise
        """
        s3_resource = boto3.resource('s3')
        bucket = s3_resource.Bucket(bucket_name)
        try:
            # Empty the bucket by deleting all objects and versions
            deleted_contents = bucket.object_versions.delete()
            # Delete the now-empty bucket
            deleted = bucket.delete()
            return (deleted, deleted_contents)
        except ClientError as e:
            print(f"Error: {e}")
            raise

    def upload_object(
        self, 
        to_s3_path: str, 
        file_bytes: bytes
    ) -> str:
        '''
        upload_to_s3('train_data.csv', 'file as bytes')

        https://boto3.amazonaws.com/v1/documentation/api/latest/reference/services/s3.html#S3.Bucket.put_object
        '''
        try:
            bucket = self._conn.Bucket(self._bucket_name)
            obj = bucket.put_object(Key=to_s3_path, Body=file_bytes)
            logger.info(obj)
            return f's3://{self._bucket_name}/{to_s3_path}'
        except Exception as err:
            logger.warning(f'{err}')
            raise Exception(err)

    def download_bucket(
        self, 
        file_list: list[str], 
        ends_with: str = '.pdf'
        speed: Literal[1, 5, 9] = 1
    ) -> bytes:
        SPEED = speed
        # compression = zipfile.ZIP_DEFLATED
        compres = zipfile.ZIP_STORED
        bucket = self._conn.Bucket(self._bucket_name)
        _path = pathlib.Path(f'{self._bucket_name}.zip')
        try:
            # create tempfile
            with NamedTemporaryFile(mode='w', suffix=_path.suffix) as tmp:
                with zipfile.ZipFile(tmp.name, 'a', compression=compres, allowZip64=True, compresslevel=SPEED) as zip_f:
                    for key in file_list:
                        assert isinstance(key, str), 'key not type str'
                        if key.endswith(ends_with):
                            logger.info(f'key: {key}')
                            logger.info(f'key type: {type(key)}')
                            with io.BytesIO() as buf:
                                try:
                                    bucket.download_fileobj(key, buf)
                                    view = buf.getvalue()
                                    buf.close()
                                    zip_f.writestr(key, view)
                                except Exception as e1:
                                    logger.error(e1)
                                    raise Exception(f'S3 Download Error: {e1}')

                    # zip_f.setpassword(b'qwerty')
                    zip_f.close()

                path = tmp.name
                logger.info(f'temp file name: {path}')
                file_size = os.path.getsize(path)
                logger.info(f'file_size: {file_size / 1024 / 1024} MB')
                with open(path, 'rb') as f:
                    return f.read()
        except Exception as e:
            msg = str(e)
            logger.error(msg)
            raise Exception(msg)

    def download_file_bytes(self, key: str) -> bytes:
        """Returns file bytes of a single object in S3 bucket for a given path.

        Args:
            key (str): path of object in buket.
                        - /top_level_dir/mid_level_dir/file_name.pdf

        Raises:
            S3DownloadError: Error downloading file from S3 bucket.

        Returns:
            bytes: Returns BytesIO buffer object.
        """
        bucket = self._conn.Bucket(self._bucket_name)
        try:
            with io.BytesIO() as buf:
                bucket.download_fileobj(key, buf)
                view = buf.getvalue()
                buf.close()
                return view
        except Exception as e:
            raise S3DownloadError(e)

    def download_to_tempfile(self, key: str) -> str:
        """Download single object in S3 bucket with given key to /tmp dir.
            - https://boto3.amazonaws.com/v1/documentation/api/latest/reference/services/s3.html#S3.Bucket.download_file

        Raises:
            S3DownloadError: If no document exists in /tmp after download.

        Returns:
            (str): /tmp file path
        """
        try:
            bucket = self._conn.Bucket(self._bucket_name)
            f_path = pathlib.Path(key)
            temp_path = f'/tmp/{f_path.name}'
            bucket.download_file(key, temp_path)
            if not os.path.exists(temp_path):
                raise S3DownloadError(f'File not downloaded to {temp_path}')
            return temp_path
        except Exception as e:
            logger.error(e)
            raise S3DownloadError(e)

    def delete_all_objects_in_bucket(self) -> bool:
        """Delete all objects in the bucket.
        Deletes all objects for versioned and non-versioned buckets.

        Raises:
            Exception: Unknown error deleting all objects in the bucket.

        Returns:
            bool: True if all objects deleted; False otherwise.
        """
        bucket = self._conn.Bucket(self._bucket_name)
        bucket_versioning = self._conn.BucketVersioning(self._bucket_name)
        try:
            if bucket_versioning.status == 'Enabled':
                bucket.object_versions.delete()
            else:
                bucket.objects.all().delete()
            return True
        except Exception as err:
            raise Exception(f'Error deleting all objects: {err!s}')

    def delete_object(self, key: str | pathlib.Path) -> bool:
        """Delete one object by key in S3 bucket.

        https://stackoverflow.com/questions/3140779/how-to-delete-files-from-amazon-s3-bucket

        Args:
            key (str): S3 Path of file to delete in bucket

        Returns:
            Any: Deleted Response dict
        """
        try:
            resp = self._conn.Object(self._bucket_name, str(key)).delete()
            logger.debug(f'deleted: {resp!s}')
            return True
        except Exception as err:
            logger.error(f'delete error: {str(err)}')
            return False

    def delete_by_prefix(
        self, 
        prefix: str
    ) -> list[dict[str, str]] | bool:
        """Delete all objects in a bucket that start with a given prefix.

        >>> b.objects.filter(Prefix="test/stuff").delete()
        [
            {u'Deleted': [{u'Key': 'test/stuff/new'}], 'ResponseMetadata': {'HTTPStatusCode': 200, 'RetryAttempts': 0, 'HostId': 'BASE64_ID_1', 'RequestId': 'REQ_ID', 'HTTPHeaders': {'x-amz-id-2': 'BASE64_ID_2', 'server': 'AmazonS3', 'transfer-encoding': 'chunked', 'connection': 'close', 'x-amz-request-id': 'REQ_ID', 'date': 'Fri, 12 May 2017 21:21:47 GMT', 'content-type': 'application/xml'}}}
        ]

        Args:
            prefix (str): prefix of files or folders to delete

        Returns:
            bool: True | False
        """
        try:
            results = self.filter_by_prefix(prefix)

            resp = results.delete()
            logger.info(f'deleted: {resp}')

            resp = resp[0]['Deleted']
            return resp
        except Exception as e:
            raise S3DeleteError(e)

    def filter_by_prefix(self, prefix: str):
        try:
            bucket = self._conn.Bucket(self._bucket_name)
            filtered_prefix = bucket.objects.filter(Prefix=prefix)
            logger.info(f'filter length: {len(list(filtered_prefix))}')
            if not list(filtered_prefix):
                raise Exception(f'No files found for filter: {prefix}')

            logger.info(f'filter s3: {filtered_prefix}')
            return filtered_prefix
        except Exception as e:
            raise Exception(e)

    def key_exists(
        self, 
        key: str, 
        bucket_name: str | None = None
    ) -> bool:
        '''
        `load:`
            - calls head_object()
            - https://boto3.amazonaws.com/v1/documentation/api/latest/reference/services/s3/object/load.html
        '''
        try:
            bucket = bucket_name if bucket_name else self._bucket_name
            # returns None if key is found in bucket
            obj = self._conn.Object(bucket, key).load()
            if obj is None:
                return True
            else:
                raise ValueError(
                    f'Object.load() should return None:: bucket_name: {bucket} - {key}')
        except (ClientError, ValueError) as e:
            logger.debug(
                f'Key {key} not in bucket {bucket}: {e}')
            return False

    def copy_file_to_bucket(self, key: str, to_bucket: str) -> bool:
        """Copy object from one bucket to another bucket

        Args:
            key (str): path to file in bucket
            to_bucket (str): bucket to copy to

        Raises:
            Exception: Exception

        Returns:
            bool: True if success; false otherwise
        """
        copy_source = {
            'Bucket': self._bucket_name,
            'Key': key
        }
        logger.info(f'from_bucket: {copy_source} to_bucket: {to_bucket}')
        try:
            bucket = self._conn.Bucket(to_bucket)
            bucket.copy(copy_source, key)
            if not self.key_exists(key, to_bucket):
                raise Exception(f'{key} not copied to {to_bucket}')
            else:
                msg = f'Copy Success: {key}'
                logger.info(msg)
                return True
        except Exception as err:
            logger.error(f'COPY Failed: {err}')
            return False

        # TODO: add config for memory usage optimization in tare down lambda
        # https://boto3.amazonaws.com/v1/documentation/api/latest/reference/services/s3.html#S3.Bucket.copy
        # bucket.copy(copy_source, key, config=s3_config)

    def move_object(self, source_key: str, destination_key: str) -> bool:
        """Move object from one key to another key in the same bucket.

        Args:
            - source_key (str): current location of object.
            - destination_key (str): Location to move object to.

        Raises:
            - ValueError: Source and destination keys must have same extension.

        Returns:
            - bool: True if move successful; False otherwise.
        """
        source = pathlib.Path(source_key)
        destination = pathlib.Path(destination_key)
        if not source.suffix == destination.suffix:
            raise ValueError(
                (
                    'Destination key must have same .ext as source: '
                    f'{source.suffix} != {destination.suffix}'
                )
            )
        try:
            bucket = self._conn.Bucket(self._bucket_name)
            bucket.copy(
                {
                    'Bucket': self._bucket_name,
                    'Key': str(source)
                }, 
                str(destination)
            )
            logger.debug(
                f"{self._bucket_name} Object copied from {source!s} to {destination!s}")
        except ClientError as e:
            logger.error(f"{self._bucket_name} Client error: {e!s}")
            return False
        except Exception as e:
            logger.error(f"{self._bucket_name} Unknown error: {e!s}")
            return False
        else:
            try:
                self.delete_object(source)
                logger.debug(f"Object deleted from {source!s}")
                return True
            except Exception as e:
                logger.error(f"Delete error: {e!s}")
                return False
```


## 3.3.3.3. Determining the appropriate metaclass
- The appropriate metaclass for a class definition is determined as follows:
    - if no bases and no explicit metaclass are given, then `type()` is used;
    - if an explicit `metaclass` is given and it is not an instance of `type()`, then it is used directly as the metaclass;
    - if an instance of `type()` is given as the explicit metaclass, or bases are defined, then the most derived metaclass is used.
- The most derived metaclass is selected from the explicitly specified `metaclass` (if any) and the metaclasses (i.e. `type(cls)`) of all specified `base classes`. 
- The most derived metaclass is one which is a subtype of all of these candidate `metaclasses`. 
- If `none` of the candidate metaclasses meets that criterion, then the class definition will fail with `TypeError`.


## 3.3.3.4. Preparing the class namespace
- Once the appropriate metaclass has been identified, then the class namespace is prepared. 
- If the metaclass has a `__prepare__` attribute, it is called as `namespace = metaclass.__prepare__(name, bases, **kwds)` (where the additional keyword arguments, if any, come from the class definition). 
- The `__prepare__` method should be implemented as a classmethod.
- The namespace returned by `__prepare__` is passed in to `__new__`, but when the final class object is created the namespace is copied into a new dict.
- If the metaclass has no `__prepare__` attribute, then the class namespace is initialised as an empty ordered mapping.

__PEP 3115__ - [Metaclasses in Python 3000](https://peps.python.org/pep-3115/)
- Introduced the `__prepare__` namespace hook

## 3.3.3.5. Executing the class body
- The class body is executed (approximately) as `exec(body, globals(), namespace)`. 
- The key difference from a normal call to `exec()` is that lexical scoping allows the class body (including any methods) to reference `names` from the `current and outer scopes` when the class definition occurs inside a function.
- However, even when the class definition occurs inside the function, methods defined inside the class still cannot see names defined at the class scope. 
- Class variables must be accessed through the first parameter of instance or class methods, or through the implicit lexically scoped `__class__` reference described in the next section.


## 3.3.3.6. Creating the class object
- Once the class namespace has been populated by executing the `class body`, the `class object` is `created` by calling `metaclass(name, bases, namespace, **kwds)` (the additional keywords passed here are the same as those passed to `__prepare__`).
- This class object is the one that will be `referenced by` the `zero-argument` form of `super()`. 
- __class__ is an implicit `closure reference` created by the compiler if any methods in a class body refer to either `__class__` or `super`. 
- This allows the zero argument form of `super()` to correctly identify the class being defined based on lexical scoping, while the class or instance that was used to make the current call is identified based on the first argument passed to the method.
- __CPython implementation detail:__
  - In CPython 3.6 and later, the `__class__` cell is passed to the metaclass as a `__classcell__` entry in the class namespace. 
  - If present, this must be propagated up to the `type.__new__` call in order for the class to be initialised correctly. 
  - Failing to do so will result in a `RuntimeError in Python 3.8`.
- When using the default metaclass type, or any metaclass that ultimately calls `type.__new__`, the following additional customization steps are invoked after creating the class object:
  - The `type.__new__` method collects all of the attributes in the class namespace that define a `__set_name__()` method;
  - Those `__set_name__` methods are called with the class being defined and the assigned name of that particular attribute;
  - The `__init_subclass__()` hook is called on the immediate parent of the new class in its method resolution order.
  - After the class object is created, it is passed to the class decorators included in the class definition (if any) and the resulting object is bound in the local namespace as the defined class.
  - When a new class is created by `type.__new__`, the object provided as the namespace parameter is copied to a new ordered mapping and the original object is discarded. 
    - The new copy is wrapped in a read-only proxy, which becomes the `__dict__` attribute of the class object.

__Links:__
- PEP 3135 - New super: https://peps.python.org/pep-3135/
    - Describes the implicit __class__ closure reference

## `__init_subclass__`
- Called whenever the class is subclassed.
- The `cls` argument is the new subclass.
- If defined as a normal instance method, Python implicitly converts it to a class method.
- Keyword arguments given to a new class are passed to the parent class `__init_subclass__()`.
- For compatibility with other base classes, consume the arguments you need and pass the rest to `super().__init_subclass__()`.

```python
class Philosopher:
    def __init_subclass__(cls, /, default_name, **kwargs):
        super().__init_subclass__(**kwargs)
        cls.default_name = default_name

class AustralianPhilosopher(Philosopher, default_name="Bruce"):
    pass
```

## `__set_name__`
- Automatically called when the owner class is created and a descriptor-like object has been assigned to a class variable.
- Receives the owner class and the attribute name.

```python
class C:
    def __set_name__(self, owner, name):
        self.owner = owner
        self.name = name

class A:
    x = C()  # Automatically calls x.__set_name__(A, "x")
```

- If the class variable is assigned after the class is created, `__set_name__()` is not called automatically.
- Call it directly if a late assignment needs the hook:

```python
class A:
    pass

c = C()
A.x = c
c.__set_name__(A, "x")
```


## **Key Differences**
| Feature            | `abc` Module                                          | Metaclasses                                                 |
|--------------------|-------------------------------------------------------|-------------------------------------------------------------|
| **Purpose**        | Enforces method implementation in subclasses.         | Controls how classes themselves are created.                |
| **Scope**          | Deals with **interfaces** and class hierarchies.      | Operates at the **class creation level**.                   |
| **Usage**          | Enforce design patterns or rules for inheritance.     | Customize behavior of classes, often dynamically.           |
| **Implementation** | Uses `@abstractmethod` decorator inside base classes. | Inherits from `type` and overrides `__new__` or `__init__`. |
| **Instantiation**  | Prevents direct instantiation of abstract classes.    | Affects class creation rather than instances.               |

- **Example**:
  ```python
  class Meta(type):
      def __new__(cls, name, bases, dct):
          dct['greet'] = lambda self: "Hello!"
          return super().__new__(cls, name, bases, dct)

  class Person(metaclass=Meta):
      pass

  p = Person()
  print(p.greet())  # Output: Hello!
  ```

## Debugging Methods with a Metaclass

```python
from functools import wraps, partial

def debug(func=None, *, prefix=''):
    if func is None:
        return partial(debug, prefix=prefix)

    @wraps(func)
    def wrapper(*args, **kwargs):
        print(prefix + func.__qualname__)
        return func(*args, **kwargs)

    return wrapper

def debugmethods(cls):
    for key, val in vars(cls).items():
        if callable(val):
            setattr(cls, key, debug(val))
    return cls

@debugmethods
class Spam:
    def a(self):
        pass

    def b(self):
        pass

class debugmeta(type):

    def __new__(cls, clsname, bases, clsdict):
        clsobj = super().__new__(cls, clsname, bases, clsdict)
        clsobj = debugmethods(clsobj)
        return clsobj

class Base(metaclass=debugmeta):
    pass

class Ham(Base):

    def a(self):
        pass

    def b(self):
        pass

if __name__ == "__main__":
    s = Spam()
    s.a()

    x = Ham()
    x.a()
```

## Examples

- In the following example, both `MyClass` and `MySubclass` are `instances` of `Meta`:

```python
class Meta(type):
    pass

class MyClass(metaclass=Meta):
    pass

class MySubclass(MyClass):
    pass

assert type(MyClass) == Meta, 'not equal to Meta'
assert type(MySubclass) == Meta, 'not equal to Meta'
assert type(MySubclass) != MyClass, 'not equal'
assert isinstance(MyClass, Meta), 'not instance of Meta'

print('MyClass type: ', type(MyClass))
print('MySubclass type: ', type(MySubclass))
```


```python
from pprint import pprint

class Prop:
    def __init__(self, attr):
        self._attr = attr

    def get(self, obj):
        return getattr(obj, self._attr)

    def set(self, obj, value):
        return setattr(obj, self._attr, value)

    def delete(self, obj):
        return delattr(obj, self._attr)

class DataMeta(type):
    def __new__(mcs, name, bases, class_dict):
        class_obj = super().__new__(mcs, name, bases, class_dict)
        # create property
        DataMeta.define_property(class_obj)
        # define __init__
        setattr(class_obj, '__init__', DataMeta.init(class_obj))
        # define __repr__
        setattr(class_obj, '__repr__', DataMeta.repr(class_obj))
        # define __eq__ & __hash__
        setattr(class_obj, '__eq__', DataMeta.eq(class_obj))
        setattr(class_obj, '__hash__', DataMeta.hash(class_obj))
        return class_obj

    @staticmethod
    def eq(class_obj):
        def _eq(self, other):
            if not isinstance(other, class_obj):
                return False
            self_values = [getattr(self, prop) for prop in class_obj.props]
            other_values = [getattr(other, prop) for prop in other.props]
            return self_values == other_values
        return _eq

    @staticmethod
    def hash(class_obj):
        def _hash(self):
            values = (getattr(self, prop) for prop in class_obj.props)
            return hash(tuple(values))
        return _hash

    @staticmethod
    def repr(class_obj):
        def _repr(self):
            # prop_values = (getattr(self, prop) for prop in class_obj.props)
            prop_values = (getattr(self, prop) for prop in class_obj.props)
            print('prop_vals: ', [i for i in prop_values])

            prop_key_values = (f'{key}={value}' for key, value in zip(class_obj.props, prop_values))
            prop_key_values_str = ', '.join(prop_key_values)
            return f'{class_obj.__name__}({prop_key_values_str})'
        return _repr

    # @staticmethod
    # def init(class_obj):
    #     def _init(self, *obj_args, **obj_kwargs):
    #         if obj_kwargs:
    #             for prop in class_obj.props:
    #                 if prop in obj_kwargs.keys():
    #                     setattr(self, prop, obj_kwargs[prop])
    #         if obj_args:
    #             for kv in zip(class_obj.props, obj_args):
    #                 setattr(self, kv[0], kv[1])
    #     return _init

    @staticmethod
    def init(class_obj):
        def _init(self, *obj_args, **obj_kwargs):
            if obj_kwargs:
                for prop in class_obj.props:
                    if prop in obj_kwargs.keys():
                        setattr(self, prop, obj_kwargs[prop])
            if obj_args:
                for kv in zip(class_obj.props, obj_args):
                    setattr(self, kv[0], kv[1])
        return _init

    @staticmethod
    def define_property(class_obj):
        for prop in class_obj.props:
            attr = f'_{prop}'
            prop_obj = property(
                fget=Prop(attr).get,
                fset=Prop(attr).set,
                fdel=Prop(attr).delete
            )
            setattr(class_obj, prop, prop_obj)
        return class_obj

class Person(metaclass=DataMeta):
    props: list[str] = ['name', 'age']

if __name__ == '__main__':
    pprint(Person.__dict__)
    p1 = Person(name='John Doe', age=25)
    print(p1)
    p2 = Person(name='Jane Doe', age=25)
    print(p1 == p2)  # False
    p2.name = 'John Doe'
    print(p1 == p2)  # True
```


# Debugging Meta-Class

```python
from functools import wraps, partial

'''1. DEBUGS FUNCTIONS'''
def debug(func=None, *, prefix=''):
    '''
    https://youtu.be/sPiWg5jSoZI?list=PLYV45E82CBTECjpsWX5btprBVa9lWm1vZ&t=1201
    - debugs functions by printing out nice error repr
    '''
    if func is None:
        return partial(debug, prefix=prefix)
    @wraps(func)
    def wrapper(*args, **kwargs):
        print(func.__qualname__)
        return func(*args, **kwargs)    
    return wrapper

'''2. DEBUGS CLASSES (just methods, not @classmethods or @staticmethods)'''
def debugmethods(cls):
    for key, val in vars(cls).items():
        if callable(val):
            setattr(cls, key, debug(val))
    return cls

# https://youtu.be/sPiWg5jSoZI?list=PLYV45E82CBTECjpsWX5btprBVa9lWm1vZ&t=1387
@debugmethods
class Spam:
    def a(self):
        pass
    
    def b(self):
        pass


'''3. Meta Class that propogates through entire class hierarchy.
   Can think of it almost as a genetic mutation. 
   https://youtu.be/sPiWg5jSoZI?list=PLYV45E82CBTECjpsWX5btprBVa9lWm1vZ&t=1589''' 
class debugmeta(type):
    
    def __new__(cls, clsname, bases, clsdict):
        clsobj = super().__new__(cls, clsname, bases, clsdict)
        clsobj = debugmethods(clsobj)
        return clsobj
    
class Base(metaclass=debugmeta):
    pass

class Ham(Base):
    
    def a(self):
        pass
    
    def b(self):
        pass
           
if __name__ == "__main__":
    s = Spam()
    s.a
    
    x = Ham()
    x.a
```
This produces the following output.
```bash
>>> import meta_programming_utube as mu
>>> q = mu.Ham
>>> q = mu.Ham()
>>> q.a
<bound method Ham.a of <meta_programming_utube.Ham object at 0x7f84952a3b50>>
>>> q.av
Traceback (most recent call last):
  File "<input>", line 1, in <module>
    q.av
AttributeError: 'Ham' object has no attribute 'av'
>>> q.be
Traceback (most recent call last):
  File "<input>", line 1, in <module>
    q.be
AttributeError: 'Ham' object has no attribute 'be'
>>> 
```

## `__init__()`
- Called after the instance has been created (by `__new__()`), but before it is returned to the caller. 
  - The arguments are those passed to the class constructor expression. 
  - If a base class has an `__init__()` method, the derived class’s `__init__()` method, if any, must explicitly call it to ensure proper initialization of the base class part of the instance; 
    - __for example:__ `super().__init__([args...]).`
- Because `__new__()` and `__init__()` work together in constructing objects (`__new__()` to create it, and `__init__()` to customize it), no non-None value may be returned by `__init__()`; 
  - Doing so will cause a TypeError to be raised at runtime.

## `__del__()`
- Called when the instance is about to be destroyed. This is also called a finalizer or (improperly) a destructor. If a base class has a __del__() method, the derived class’s __del__() method, if any, must explicitly call it to ensure proper deletion of the base class part of the instance.
- It is possible (though not recommended!) for the `__del__()` method to postpone destruction of the instance by creating a new reference to it. This is called object resurrection. It is implementation-dependent whether __del__() is called a second time when a resurrected object is about to be destroyed; 
  - NOTE: the current CPython implementation only calls it once.
- It is not guaranteed that `__del__()` methods are called for objects that still exist when the interpreter exits.

## `__repr__()`
- Called by the repr() built-in function to compute the “official” string representation of an object. 
    - If at all possible, this should look like a valid Python expression that could be used to recreate an object with the same value (given an appropriate environment). 
    - If this is not possible, a string of the form <...some useful description...> should be returned. 
    - The return value must be a string object. 
    - If a class defines `__repr__()` but not `__str__()`, then `__repr__()` is also used when an “informal” string representation of instances of that class is required.
- This is typically used for debugging, so it is important that the representation is information-rich and unambiguous.
```python
class ReprEx:
    '''
    in: re = ReprEx('red')
        print(re)

    out: color is: red
    '''
    def __init__(self, color: str):
        self.color = color

    def __repr__(self):
        return f'color is: {self.color}'
# re = ReprEx('red')
# print(re)

# out: color is: red
```


## `__hash__(self)`

__Summary:__
- If a class does not define an `__eq__()` method it should not define a `__hash__()` operation either; 
    - if it defines `__eq__()` but not `__hash__()`, its instances will not be usable as items in hashable collections. 
    - If a class defines mutable objects and implements an `__eq__()` method, it should not implement `__hash__()`, since the implementation of hashable collections requires that a key’s hash value is `immutable` (if the object’s hash value changes, it will be in the wrong `hash bucket`).

__Description:__
- Called by built-in function `hash()` and for operations on members of hashed collections including set, frozenset, and `dict.__hash__()` should return an integer. 
- The only required property is that objects which compare equal have the same hash value; 
    - it is advised to mix together the hash values of the components of the object that also play a part in comparison of objects by packing them into a tuple and hashing the tuple. 
`Example:`
```python
def __hash__(self):
    return hash((self.name, self.nick, self.color))
```
- User-defined classes have `__eq__()` and `__hash__()` methods by default; 
    - with them, all objects compare unequal (except with themselves) and `x.__hash__()` returns an appropriate value such that `x == y` implies both that `x is y and hash(x) == hash(y)`.
- A class that overrides `__eq__()` and does not define `__hash__()` will have its `__hash__()` implicitly set to None. When the `__hash__()` method of a class is `None`, instances of the class will raise an appropriate `TypeError` when a program attempts to retrieve their hash value, and will also be correctly identified as unhashable when checking `isinstance(obj, collections.abc.Hashable)`.
- If a class that overrides `__eq__()` needs to retain the implementation of `__hash__()` from a parent class, the interpreter must be told this explicitly by setting `__hash__ = <ParentClass>.__hash__.`
- If a class that does not override `__eq__()` wishes to suppress hash support, it should include `__hash__ = None` in the class definition. 
- A class which defines its own `__hash__()` that explicitly raises a TypeError would be incorrectly identified as hashable by an `isinstance(obj, collections.abc.Hashable)` call.

__Note:__ 
- By default, the `__hash__()` values of `str` and `bytes` objects are `“salted”` with an unpredictable random value. 
- Although they remain constant within an individual Python process, they are not predictable between repeated invocations of Python.
- This is intended to provide protection against a denial-of-service caused by carefully-chosen inputs that exploit the worst case performance of a dict insertion, `O(n2)` complexity. 
    - See http://www.ocert.org/advisories/ocert-2011-003.html for details.
- Changing hash values affects the iteration order of sets. 
- Python has never made guarantees about this ordering (and it typically varies between 32-bit and 64-bit builds).
- See also `PYTHONHASHSEED`.


## `object.__bool__(self)`
- Called to implement truth value testing and the `built-in` operation `bool()`; 
    - should return False or True. 
- When this method is not defined, `__len__()` is called, `if it is defined`, and the object is considered `true` if its result is `nonzero`. 
- If a class defines neither `__len__()` nor `__bool__()`, all its instances are considered `true`.


## `object.__getattr__(self, name)`
__SUMMARY__
- Looks up attribute with `.` name syntax.

__DESCRIPTION:__
- Called when the default attribute access fails with an `AttributeError` 
    - (either `__getattribute__()` raises an `AttributeError` because name is not an instance attribute or an attribute in the class tree for self; 
        - or `__get__()` of a name property raises `AttributeError`). 
- This method should either `return` the (computed) attribute value or `raise` an `AttributeError` exception.

__Note:__
- If the attribute is found through the normal mechanism, `__getattr__()` is not called. 
- (This is an intentional asymmetry between `__getattr__()` and `__setattr__()`).
- This is done both for efficiency reasons and because otherwise `__getattr__()` would have no way to access other attributes of the instance. 
- Note that at least for instance variables, you can fake total control by not inserting any values in the instance attribute dictionary (but instead inserting them in another object). 
    - See the `__getattribute__()` method below for a way to actually get total control over attribute access.


## `object.__getattribute__(self, name)`
- Called unconditionally to implement attribute accesses for instances of the class. 
- If the class also defines `__getattr__()`, the latter will not be called unless `__getattribute__()` either calls it explicitly or raises an AttributeError. 
- This method should return the (computed) attribute value or raise an AttributeError exception. 
- In order to avoid infinite recursion in this method, its implementation should always call the base class method with the same name to access any attributes it needs, for example, `object.__getattribute__(self, name)`.
__Note:__ 
- This method may still be bypassed when looking up special methods as the result of implicit invocation via language syntax or built-in functions. See Special method lookup.
For certain sensitive attribute accesses, raises an auditing event `object.__getattr__` with arguments obj and name.


## `object.__setattr__(self, name, value)`
- Called when an attribute assignment is attempted. 
- This is called instead of the normal mechanism 
    - (i.e. store the value in the instance dictionary). 
- name is the attribute name, value is the value to be assigned to it.
- If `__setattr__()` wants to assign to an instance attribute, it should call the base class method with the same name, for example, `object.__setattr__(self, name, value)`.

For certain sensitive attribute assignments, raises an auditing event `object.__setattr__` with arguments obj, name, value.

## `object.__delattr__(self, name)`
- Like `__setattr__()` but for attribute deletion instead of assignment. 
- This should only be implemented if del obj.name is meaningful for the object.
- For certain sensitive attribute deletions, raises an auditing event `object.__delattr__` with arguments obj and name.


## `object.__dir__(self)`
- Called when `dir()` is called on the object. 
- A `sequence must` be `returned`. 
- `dir()` converts the returned sequence to a `list` and `sorts it`.




# Class Hierarchy

`object -> (list, dict, tuple, set)`

- Every data type in Python is actually a class, and all built-in classes reside in a hierarchy. 
- The topmost or root class of this hierarchy is `object`.
- When you define a new class and omit the parent class from the syntax, 
  - Python `automatically` installs this class under the `object class`.
    - Dont need to `class MyClass(object):` as it is done automatically in `python 3`.
- When you design a new set of collection classes, it’s generally not a good idea to subclass under a built-in Python collection class, such as `str` or `list`. 
- Instead, you should develop your own classes to conform to interfaces and place the topmost class in your hierarchy under the object class.


# OOP and Meta Programming
- OOP is about code reuse and attribute lookup through class trees.
- Inheritance reuses behavior; meta-programming customizes how classes and attributes are created, found, validated, and called.
- Python features commonly used to enforce constraints from derived classes back toward base classes include:
  - Abstract base classes.
  - Metaclasses.
  - `__init_subclass__()`.
  - Descriptors and properties.


# Inheritance

## Summary
| Base Class| Behavior                                | Mutable | Primary Use Case                                    |
|-----------|-----------------------------------------|---------|-----------------------------------------------------|
| `dict`    | Dictionary-like key-value storage       | Yes     | Extending or customizing dictionary behavior.       |
| `int`     | Numeric type with arithmetic operations | No      | Extending numeric behavior or adding validation.    |
| `object`  | Base class for all objects in Python    | N/A     | Building custom objects without predefined behavior.|


## dict Inheritance

- You can view a dictionary as a set of key/value pairs called entries. 
- However, a dictionary’s interface is rather different from that of a set. 
- As you know from using Python’s dict type, values are inserted or replaced at given keys using the subscript operator []. 
- The method pop removes a value at a given key, and the methods keys and values return iterators on a dictionary’s set of keys and collection of values, respectively. 
- The `__iter__` method supports a for loop over a dictionary’s keys. 
- The method get allows you to access a value at a key or recover by returning a default value if the key is not present.
- The common collection methods are also supported. 

- Class inheritance behavior depends on the base class it inherits from. 
- Each base class provides a unique foundation depending on whether the behavior is data-structure-specific or purely object-oriented.
- Provides basic features for defining custom behavior in objects.
- Doesn't inherit behavior from other data structures (like `dict` or `int`), so it starts as a clean slate for custom implementation.
- When a class inherits from `dict`, it behaves like a **dictionary** and gains all the built-in methods and properties of a `dict`, such as:
  - Key-value storage.
  - Includes Methods: 
    - `.get()`, `.keys()`, `.values()`, `.items()`, `.update()`, `clear()`, `copy()`, `fromkeys()`, `pop()`, `popitem()`, `setdefault()`
  - Supports iteration, indexing, and key-value assignment (`obj[key] = value`).
- A dictionary can also be viewed as a set of key/value entries:
  - Values are inserted or replaced at keys using the subscript operator (`obj[key] = value`).
  - `pop()` removes a value at a key.
  - `keys()` and `values()` return views over the dictionary keys and values.
  - `__iter__()` supports looping over dictionary keys.
  - `get()` reads a value at a key or returns a default when the key is missing.

#### Example:
```python
class CustomDict(dict):
    def __getitem__(self, key):
        return super().get(key, "Key not found")

obj = CustomDict(a=1, b=2)
print(obj['a'])  # Output: 1
print(obj['c'])  # Output: Key not found
```

#### Unique Properties:
- It acts like a dictionary but allows custom behaviors through method overrides.
- Supports dictionary-like operations while still being extendable with additional methods.

## int Inheritance
- When a class inherits from `int`, it behaves like an **integer** and gains:
  - Arithmetic and bitwise operations (`+`, `-`, `*`, `//`, `%`, etc.).
  - Methods like `.bit_length()`, `.to_bytes()`, `.from_bytes()`, etc.
  - Immutable property since `int` is immutable.

#### Example:
```python
class CustomInt(int):
    def __add__(self, other):
        return super().__add__(other) * 2  # Custom addition behavior

obj = CustomInt(3)
print(obj + 2)  # Output: 10
```

#### Unique Properties:
- Acts as a numeric type but allows overriding behaviors for arithmetic operations (`__add__`, `__sub__`, etc.).
- Maintains immutability since `int` is immutable.


## object Inheritance
- When a class inherits from `object` (the default base class in Python 3), it provides:
  - Basic object behavior.
  - Built-in methods like `__str__()`, `__repr__()`, `__eq__()`, and `__hash__()`.
  - Customization using `__slots__` for memory optimization.
  - Support for descriptors, properties, and decorators.

#### Example:
```python
class CustomObject(object):
    def __init__(self, value):
        self.value = value
    
    def __repr__(self):
        return f"CustomObject({self.value})"

obj = CustomObject(5)
print(obj)  # Output: CustomObject(5)
```


## list
- A Python class that inherits from the built-in `list` class will have all the behaviors and attributes of a standard Python list. It can also be extended to include custom behavior or override existing behavior. Here's a breakdown of its default behavior and attributes:
- If you need more control or need a more robust implementation, consider using composition (wrapping a `list` instead of inheriting) to avoid potential pitfalls with inheritance.
### **Use Cases**
Inheriting from `list` is useful when you want a data structure that behaves like a list but with additional constraints or functionality:
- Logging or tracking modifications.
- Automatically validating inputs when items are added.
- Creating a list with custom sorting behavior.
- Adding domain-specific methods (e.g., `.sum()`, `.average()`).

### **Behavior of a Class Inheriting from `list`**
1. **Dynamic Resizing:**
   - It inherits the dynamic resizing capability of Python lists. You can append, remove, and modify elements.
2. **Index-Based Access:**
   - Supports indexed access, slicing, and iteration, just like any list.
3. **Mutable:**
   - The inherited class remains mutable. You can change elements in place.
4. **Supports All List Methods:**
   - Methods like `.append()`, `.extend()`, `.pop()`, `.insert()`, `.remove()`, `.reverse()`, `.sort()`, etc., work as they do with standard lists.
5. **Supports Built-in Functions:**
   - Functions like `len()`, `max()`, `min()`, `sum()`, and `sorted()` work on the class without any additional implementation.
6. **Iterability:**
   - You can iterate over the object directly using a `for` loop or comprehensions.
7. **Equality and Comparison:**
   - The behavior of equality (`==`) and ordering (`<`, `>`, etc.) depends on the elements stored in the list.

### **Attributes and Methods**
The class inherits all the methods and attributes of a Python `list`. Here are some key methods:
#### **Standard List Methods**
- **Adding Elements:**
  - `.append(item)`
  - `.extend(iterable)`
  - `.insert(index, item)`
- **Removing Elements:**
  - `.remove(item)`
  - `.pop(index)`
  - `.clear()`
- **Searching and Counting:**
  - `.index(item)`
  - `.count(item)`
- **Reordering:**
  - `.reverse()`
  - `.sort(key=None, reverse=False)`
- **Copying:**
  - `.copy()`

#### **Magic Methods (Dunder Methods)**
These allow you to customize or use the object in a more Pythonic way:
- `__getitem__(index)`: For indexing and slicing (`obj[index]`).
- `__setitem__(index, value)`: For setting an item at a specific index.
- `__delitem__(index)`: For deleting an item.
- `__len__()`: Returns the length of the list.
- `__iter__()`: For iterating over the list.
- `__contains__(item)`: For checking membership (`item in obj`).
- `__add__(other)`: For concatenation with another list.
- `__iadd__(other)`: For in-place addition.
- `__mul__(n)`: For repetition (`obj * n`).
- `__imul__(n)`: For in-place repetition.
- `__repr__()` / `__str__()`: String representation.

### **Extending Functionality**
You can customize or extend the class's behavior by overriding methods or adding new ones. For example:

```python
class CustomList(list):
    def append(self, item):
        # Log every item that is added
        print(f"Adding item: {item}")
        super().append(item)

    def __getitem__(self, index):
        # Custom message when accessing an element
        print(f"Accessing index {index}")
        return super().__getitem__(index)

    def sum(self):
        # Custom method to return the sum of all elements
        return sum(self)

my_list = CustomList([1, 2, 3])
my_list.append(4)         # Output: Adding item: 4
print(my_list[2])         # Output: Accessing index 2
print(my_list.sum())      # Output: 10
```

## set-like Interfaces
Note also that AbstractSet, unlike AbstractBag, is not a subclass of AbstractCollection. 

The reason for this is that AbstractSet does not introduce any new instance variables for data, but just defines additional methods peculiar to all sets. 

You now explore the array-based implementation to clarify who is inheriting what from whom in this hierarchy.

- `set`-like classes usually add set-specific behavior such as intersection, union, difference, and subset checks.
- Common methods and operators:
  - `__and__()` for intersection.
  - `__or__()` for union.
  - `__sub__()` for difference.
  - `issubset()`.
- An abstract set interface does not always need to inherit from a general collection base if it does not introduce new instance data and only adds set-specific methods.

__Methods:__
- `__and__()`
- `__or__()`
- `__sub__()`
- `issubset`

## `super()`

- `super()` delegates a method call to the next class in the method resolution order (MRO).
- In single inheritance this usually means "call the parent class".
- In multiple inheritance, `super()` allows cooperative delegation across the full MRO.



# Class Instances and Attribute Lookup

- Class instances are created by calling a class object.
- Each instance has a namespace implemented as a dictionary. This is the first place normal attribute references are searched.
- When an attribute is not found on the instance, Python continues searching the instance's class and its base classes.
- If a class attribute is a user-defined function object, accessing it through an instance transforms it into a bound method whose `__self__` attribute is the instance.
- Static method and class method objects are also transformed during lookup.
- Descriptors can make an attribute retrieved from an instance differ from the object actually stored in the class `__dict__`.
- If no class attribute is found and the object's class has `__getattr__()`, Python calls `__getattr__()` to satisfy the lookup.
- Attribute assignments and deletions update the instance dictionary, unless the class defines `__setattr__()` or `__delattr__()`.
- Class instances can emulate numbers, sequences, or mappings by defining special methods.
- Special attributes:
  - `__dict__` is the instance attribute dictionary.
  - `__class__` is the instance's class.


# Operator Overloading

## Summary

- A __special method__ (also known as a __dunder method__, short for "double underscore").

<!-- ![common-python-operator-overload-methods](./common-operator-overload-methods.png) -->

| Method                                                     | Implements                    | Called for                                                                                                                             |
|------------------------------------------------------------|-------------------------------|----------------------------------------------------------------------------------------------------------------------------------------|
| `__new__`                                                  | Creation                      | Object creation, before `__init__`                                                                                                     |
| `__init__`                                                 | Constructor                   | Object creation: `X = Class(args)`                                                                                                     |
| `__del__`                                                  | Destructor                    | Object reclamation of `X`                                                                                                              |
| `__enter__`, `__exit__`                                    | Context manager               | `with obj as var:`                                                                                                                     |
| `__add__`                                                  | Operator `+`                  | `X + Y`, `X += Y` if no `__iadd__`                                                                                                     |
| `__or__`                                                   | Operator `|` (bitwise OR)     | `X | Y`,`X |= Y` if no `__ior__`                                                                                                       |
| `__repr__`, `__str__`                                      | Printing, conversions         | `print(X)`, `repr(X)`, `str(X)`                                                                                                        |
| `__call__`                                                 | Function calls                | `X(*args, **kargs)`                                                                                                                    |
| `__getattr__`                                              | Attribute fetch               | `X.undefined`                                                                                                                          |
| `__setattr__`                                              | Attribute assignment          | `X.any = value`                                                                                                                        |
| `__delattr__`                                              | Attribute deletion            | `del X.any`                                                                                                                            |
| `__getattribute__`                                         | Attribute fetch               | `X.any`                                                                                                                                |
| `__getitem__`                                              | Indexing, slicing, iteration  | `X[key]`, `X[i:j]`, for loops and other iterations if no `__iter__`                                                                    |
| `__setitem__`                                              | Index and slice assignment    | `X[key] = value`, `X[i:j] = iterable`                                                                                                  |
| `__delitem__`                                              | Index and slice deletion      | `del X[key]`, `del X[i:j]`                                                                                                             |
| `__len__`                                                  | Length                        | `len(X)`, truth tests if no `__bool__`                                                                                                 |
| `__bool__`                                                 | Boolean tests                 | `bool(X)`, truth tests (named `__nonzero__` in 2.X)                                                                                    |
| `__lt__`, `__gt__`, `__le__`, `__ge__`, `__eq__`, `__ne__` | Comparisons                   | `X < Y`, `X > Y`, `X <= Y`, `X >= Y`, `X == Y`, `X != Y` (or else `__cmp__` in 2.X only)                                               |
| `__radd__`                                                 | Right-side operators          | `Other + X`                                                                                                                            |
| `__iadd__`                                                 | In-place augmented operators  | `X += Y` (or else `__add__`)                                                                                                           |
| `__iter__`, `__next__`                                     | Iteration contexts            | `I = iter(X)`, `next(I)`; for loops, if no `__contains__`, all comprehensions, `map(F, X)`, others (`__next__` is named `next` in 2.X) |
| `__contains__`                                             | Membership test               | `item in X` (any iterable)                                                                                                             |
| `__index__`                                                | Integer value                 | `hex(X)`, `bin(X)`, `oct(X)`, `O[X]` (replaces 2.X `__oct__`, `__hex__`)                                                               |
| `__get__`, `__set__`, `__delete__`                         | Descriptor attributes         | `X.attr`, `X.attr = value`, `del X.attr`                                                                                               |

<!-- ## Index Iteration: \__getitem__ -->

## `__new__`

```python
class M(type):

    def __new__(cls, name, bases, body):
        print(f'M.__new__({cls!r}, {name!r}, {bases!r}, {body!r})')
        return super().__new__(cls, name, bases, body)
    
    def __init__(self, name, bases, body):
        print(f'M.__init__({self!r}, {name!r}, {bases!r}, {body!r})')
        return super().__init__(self, name, bases, body)

class T(metaclass=M):
    pass
```

```python
from builtins import __build_class__

def __build_class__(*args, bc=__build_class__, **kwargs):
    print(f'__build_class__({args!r}, {kwargs!r}')
    return bc(*args, **kwargs)

import builtins
builtins.__build_class__ = __build_class__

class T:
    pass
```

```python
from dis import dis
def f():
    class T:
        pass

dis(f)
```

## `__init__`
- Called when a class is instantiated (created).
- Can be referred to as *set-up actions*.
- Called after the instance has been created by `__new__()`, but before it is returned to the caller.
- The arguments are those passed to the class constructor expression.
- If a base class has an `__init__()` method, a derived class should call it explicitly when the base class needs initialization:
  ```python
  super().__init__(*args, **kwargs)
  ```
- `__init__()` must not return a non-`None` value. Returning anything else raises `TypeError`.

## `__del__`
- Called when a class is destroyed.
- Can be referred to as *"clean up actions"* or *"tare down actions"*.
- The `__del__` method in Python is a __destructor__ method that is called when an object is about to be destroyed.
- It is primarily used for __cleanup actions__, such as closing files, releasing resources, or disconnecting from databases when an object is no longer needed.  
- For better resource management, prefer Python’s __context managers__ using the `with` statement and the `__enter__` and `__exit__` methods instead of `__del__`.

### Syntax
```python
class MyClass:
    def __del__(self):
        print("Destructor called, object deleted.")
```

### Key Points
1. __Automatic Invocation__:
  - Python automatically calls the `__del__` method when an object goes out of scope or its reference count drops to zero.
2. __Garbage Collection__:
  - Python uses __reference counting__ and a __garbage collector__ to clean up unused objects. The `__del__` method is invoked as part of this process.
3. __Explicit Deletion__:
  - You can forcefully delete an object using the `del` keyword:
  ```python
  obj = MyClass()
  del obj  # __del__ will be called immediately
  ```
4. __Use Cases__:
  - Closing files or network connections.
  - Releasing locks or database connections.
  - Deleting temporary resources.

### Example

```python
class FileManager:

    def __init__(self, filename):
        self.file = open(filename, 'w')
        print("File opened.")

    def __del__(self):
        self.file.close()
        print("File closed.")

# Create an object
manager = FileManager("test.txt")
# Delete the object explicitly
del manager
# File opened.
# File closed.
```

### __Important Notes__
1. __Circular References__:
  - If objects are involved in circular references, `__del__` may not be called because Python’s garbage collector cannot reclaim them immediately.
2. __Exceptions in `__del___`__:
  - Exceptions raised inside `__del__` are ignored, and Python prints a warning instead of crashing.
3. __Avoid Overusing `__del__`__:
  - Explicit resource management using context managers (`with` statements) is often more robust than relying on `__del__`.

```python
class Life:

    def __init__(self, name='unknown'):
        print('Hello ' + name)
        self.name = name

    def live(self):
        print(self.name)

    def __del__(self):
        print('Goodbye ' + self.name)

brian = Life('Brian')
# Hello Brian
brian.live()
# Brian
brian = 'loretta'
# Goodbye Brian
```

## `__str__`
- Called by str(object) and the built-in functions format() and print() to compute the “informal” or nicely printable string representation of an object. 
  - The return value must be a string object.
- This method differs from `object.__repr__()` in that there is no expectation that `__str__()` return a valid Python expression: 
  - a more convenient or concise representation can be used.
- The default implementation defined by the built-in type object calls `object.__repr__()`.

### Examples

```python
class StringEx:
    '''
    in: se = StringEx('red')
        print(se)

    out: color is: red
    '''
    def __init__(self, color: str):
        self.color = color

    def __str__(self):
        return f'color is: {self.color}'

se = StringEx('red')
print(se)
# out: color is: red
```

## `__repr__()`
- String Representation.
- Called by `repr()` to compute the official string representation of an object.
- When practical, `__repr__()` should return a valid Python expression that could recreate the object.
- If a recreating expression is not practical, return an information-rich and unambiguous string.
- If a class defines `__repr__()` but not `__str__()`, Python also uses `__repr__()` for the informal string representation.

### Examples

```python
import datetime

class Chicken(object):

    def __init__(self, breed: str, color: str, dob: datetime.date) -> None:
        self.breed = breed
        self.color = color
        self.dob = dob

    def __repr__(self):
        '''
        - Output should produce executeable code.
        - !r is string formatted repr
        '''
        return (
            f'{type(self).__name__}'
            f'({self.breed!r},' 
            f'{self.color!r},' 
            f'{self.dob!r})'
        )

chicken = Chicken('english', 'yellow', datetime.date.today())
# print(chicken)
# Chicken('english','yellow',datetime.date(2023, 11, 27))
```

## `__add__`
- Used to define the behavior of the __`+` operator__ for objects of a class.  
- Allows you to customize the behavior of the `+` operator.
- Allows __operator overloading__ for the `+` operator, enabling custom behavior when adding two objects of a user-defined class.
- Useful for mathematical operations, combining objects, or defining custom rules for addition in user-defined classes.
- Use it carefully with type checks and fallback methods (`__radd__`) for robustness.

### __Syntax:__
```python
class MyClass:

    def __add__(self, other):
        # Define addition behavior
        return result
```

### __How It Works:__
- When you use the `+` operator like `a + b`, Python internally calls:
  ```python
  a.__add__(b)
  ```
- You can customize this behavior by defining the `__add__` method in your class.

### __Example 1: Adding Complex Numbers__
```python
class Complex:

    def __init__(self, real, imag):
        self.real = real
        self.imag = imag

    def __add__(self, other):
        return Complex(self.real + other.real, self.imag + other.imag)

    def __str__(self):
        return f"{self.real} + {self.imag}i"

c1 = Complex(2, 3)
c2 = Complex(1, 4)

result = c1 + c2  # Calls c1.__add__(c2)
print(result)     # Output: 3 + 7i
```

### __Example 2: Adding Custom Data Structures__

```python
class Vector:

    def __init__(self, x, y):
        self.x = x
        self.y = y

    def __add__(self, other):
        return Vector(self.x + other.x, self.y + other.y)

    def __repr__(self):
        return f"Vector({self.x}, {self.y})"

v1 = Vector(1, 2)
v2 = Vector(3, 4)
v3 = v1 + v2  # Calls v1.__add__(v2)
print(v3)     # Output: Vector(4, 6)
```

### Important Notes
1. __Type Checking__:
  - It's a good practice to check if the operand (`other`) is of the expected type before performing operations:
  ```python
  def __add__(self, other):
      if not isinstance(other, Vector):
          raise TypeError("Operands must be Vector objects")
      return Vector(self.x + other.x, self.y + other.y)
  ```
2. __Fallback for Unsupported Types__:
  - If the `__add__` method is __not implemented__ or the operand types are __incompatible__, Python raises a __TypeError__:
  ```python
  TypeError: unsupported operand type(s) for +: 'Vector' and 'int'
  ```
3. __Reverse Addition__ (`__radd__`):
   - If the left operand does __not support addition__, Python tries the __right-hand operand__'s `__radd__` method:

     ```python
     class A:
         def __radd__(self, other):
             return "Right Add Called!"

     print(1 + A())  # Output: "Right Add Called!"
     ```

## `__or__`
- The __`__or__`__ method in Python is a __special method__ (dunder method) that defines the behavior of the __`|` (bitwise OR)__ operator for custom objects.  
- The `__or__` method customizes the behavior of the `|` operator for custom classes.
- It is useful for __bitwise operations__ and __set-like unions__.
- Supports fallback handling via __`__ror__`__ for reversed operands.

### Purpose
- It enables __operator overloading__ for the __`|`__ operator, allowing custom behavior when performing __bitwise OR__ or __set union__ operations.

### Syntax
```python
class MyClass:
    def __or__(self, other):
        # Define behavior for |
        return result
```

### How It Works
When you use:
```python
result = a | b
```

Python internally calls:
```python
result = a.__or__(b)
```

### Examples
#### 1. Bitwise OR for Custom Objects
```python
class Flags:

    def __init__(self, value):
        self.value = value

    def __or__(self, other):
        # Perform bitwise OR on values
        return Flags(self.value | other.value)

    def __repr__(self):
        return f"Flags({self.value})"

f1 = Flags(0b0101)  # Binary: 0101
f2 = Flags(0b0011)  # Binary: 0011
result = f1 | f2   # Calls f1.__or__(f2)
print(result)      # Output: Flags(7) -> Binary: 0111
```
#### 2. Set Union Behavior
```python
class CustomSet:

    def __init__(self, elements):
        self.elements = set(elements)

    def __or__(self, other):
        # Perform union of sets
        return CustomSet(self.elements | other.elements)

    def __repr__(self):
        return f"CustomSet({self.elements})"

s1 = CustomSet([1, 2, 3])
s2 = CustomSet([3, 4, 5])
result = s1 | s2   # Calls s1.__or__(s2)
print(result)      # Output: CustomSet({1, 2, 3, 4, 5})
```
### Key Notes
1. __Fallback with `__ror__`:__
  - If the *left-hand operand* does not support the `|` operator, Python tries the *right-hand operand's* `__ror__` method.
  - Example:
     ```python
     class A:

        def __ror__(self, other):
            return "Right OR Called!"

     print(1 | A())  # Output: "Right OR Called!"
     ```
2. Default Behavior for Built-in Types:
   - For __integers__, `|` performs a __bitwise OR__ operation:
     ```python
     result = 5 | 3  # Binary: 0101 | 0011 = 0111
     print(result)   # Output: 7
     ```
   - For __sets__, `|` performs a __union__:
     ```python
     result = {1, 2} | {2, 3}
     print(result)   # Output: {1, 2, 3}
     ```
3. __Type Checking in Custom Classes:__
   - You should check operand types to avoid errors:
     ```python
     def __or__(self, other):
         if not isinstance(other, Flags):
             raise TypeError("Operands must be Flags objects")
         return Flags(self.value | other.value)
     ```

## `__call__`
- Called when an instance is called like a function.
- Called to create a new instance of class cls. `__new__()` is a static method (special-cased so you need not declare it as such) that takes the class of which an instance was requested as its first argument. 
  - The remaining arguments are those passed to the object constructor expression (the call to the class). 
  - The return value of `__new__()` should be the new object instance. 
    - `(usually an instance of cls)`.
- Typical implementations create a new instance of the class by invoking the superclass’s `__new__()` method using `super().__new__(cls[, ...])` with appropriate arguments and then modifying the newly-created instance as necessary before returning it.
- If `__new__()` is invoked during object construction and it returns an instance of cls, then the new instance’s `__init__()` method will be invoked like `__init__(self[, ...])`, where self is the new instance and the remaining arguments are the same as were passed to the object constructor.
- If `__new__()` does not return an instance of cls, then the new instance’s `__init__()` method will not be invoked.
- `__new__()` is intended mainly to allow subclasses of immutable types (like int, str, or tuple) to customize instance creation. 
  - It is also commonly overridden in custom metaclasses in order to customize class creation.
- If this method is defined, `x(arg1, arg2, ...)` roughly translates to `type(x).__call__(x, arg1, arg2, ...)`.
- Use `__call__` when an object has state and a clear primary behavior that should feel function-like.
- It is often useful for command objects, configurable functions, decorators, and wrappers around callable behavior.

```python
class Multiplier:
    def __init__(self, factor):
        self.factor = factor

    def __call__(self, value):
        return value * self.factor

double = Multiplier(2)
print(double(10))  # Output: 20
```

## `__getattr__`
- Attribute Access if attr doesnt exist.
- Defines custom behavior for attribute access on an object, __when the requested attribute does not exist__.  
- When to Use `__getattr__`
  - To handle __missing attributes gracefully__.
  - For __dynamic property access__ based on external data sources (e.g., APIs, databases).
  - Implementing __proxies__ and __wrappers__ that forward calls to other objects.
- __Key Points__
  1. __Triggered Only for Missing Attributes__:  
    - Invoked __only when the attribute is not already defined__ in the object.
  2. __Fallback for Dynamic Attributes__:  
    - Useful for implementing __dynamic attributes__ or __proxies__ where attribute names are not fixed at runtime.
  3. __Return Value__:  
    - You can return a default value
    - raise an error.
    - compute a dynamic value when an attribute is accessed.
- Comparison with `__getattribute__`:
  - `__getattribute__`: Called __for every attribute access__, whether it exists or not.  
  - `__getattr__`: Called __only for missing attributes__.

### __Usage__
```python
class Example:
    def __init__(self, name):
        self.name = name

    def __getattr__(self, attr):
        return f"'{attr}' attribute not found"

obj = Example("John")
print(obj.name)         # Output: John (existing attribute)
print(obj.age)          # Output: 'age' attribute not found (non-existent attribute)
```

### __Practical Example__

__Dynamic Attribute Handling__
```python
class DynamicAttributes:
    def __getattr__(self, attr):
        # Provide a default value for any missing attribute
        return f"Dynamic value for {attr}"

obj = DynamicAttributes()
print(obj.some_attribute)  # Output: Dynamic value for some_attribute
```

__Proxy Pattern Example__
```python
class Proxy:

    def __init__(self, target):
        self._target = target

    def __getattr__(self, name):
        # Redirects attribute lookup to the target object
        return getattr(self._target, name)

class Target:

    def say_hello(self):
        return "Hello!"

proxy = Proxy(Target())
print(proxy.say_hello())  # Output: Hello!
```

Examples

```python
class T:
    def __getattr__(self, attr):
        return attr.upper()

obj = T()
print(f'{obj.abc = }')
```

## `__setattr__`
- A special method, called __whenever an attribute is set__ on an object.
- Allows you to __override or customize the behavior of attribute assignment__.
- Difference between `__setattr__` and `__setitem__`:
  - `__setattr__`:
    - Handles setting __object attributes__ (e.g., `obj.attr = value`).
  - `__setitem__`:
    - Handles __item assignments__ (e.g., `obj[key] = value` for custom dictionary-like classes).
- When to Use `__setattr__`
  - Enforcing __data validation__ or __type checking__.
  - Creating __read-only__ or __protected attributes__.
  - Implementing __dynamic attributes__ or __logging changes__ to attributes.
  - Wrapping or proxying behavior for __external resources__.

### Syntax
```python
def __setattr__(self, name, value):
    # Custom logic for setting an attribute
    ...
```
### Parameters
- `name`: The name of the attribute being assigned.  
- `value`: The value being assigned to the attribute.

### Example
```python
class Example:
    def __setattr__(self, name, value):
        print(f"Setting {name} to {value}")
        # Assign the value to the attribute using 'super()' to avoid recursion
        super().__setattr__(name, value)

obj = Example()
obj.attr = 42  # Output: Setting attr to 42
print(obj.attr)  # Output: 42
```

### __Key Concepts__
1. __Custom Logic During Attribute Assignment__:  
   - Allows you to __validate, log, or transform__ data before saving it.
2. __Avoid Infinite Recursion__:  
   - Directly assigning to `self.name` inside `__setattr__` will call `__setattr__` again, leading to __infinite recursion__.  
   - Instead, use:
    ```python
    super().__setattr__(name, value)
    ```
3. __Works for Both New and Existing Attributes__
   - Unlike __`__getattr__`__, which handles only __missing attributes__, __`__setattr__`__ is triggered for __all attribute assignments__.

### __Practical Examples__

__1. Enforcing Data Validation__:
```python
class Person:

    def __setattr__(self, name, value):
        if name == "age" and value < 0:
            raise ValueError("Age cannot be negative")
        super().__setattr__(name, value)

p = Person()
p.age = 25  # Works fine
p.age = -5  # Raises ValueError: Age cannot be negative
```

__2. Logging Changes__:

```python
class Logger:

    def __setattr__(self, name, value):
        print(f"Attribute '{name}' is set to '{value}'")
        super().__setattr__(name, value)

log = Logger()
log.level = "DEBUG"  # Output: Attribute 'level' is set to 'DEBUG'
```

__3. Read-Only Attributes__:

```python
class ReadOnly:

    def __setattr__(self, name, value):
        if hasattr(self, name):  # Prevent changes to existing attributes
            raise AttributeError(f"Cannot modify {name}")
        super().__setattr__(name, value)

obj = ReadOnly()
obj.value = 100  # Allowed
obj.value = 200  # Raises AttributeError
```

## `__delattr__`
- A special method that is called __when an attribute is deleted__ from an object using the `del` statement.
- Allows you to __customize or control the behavior of attribute deletion__.
- When to Use `__delattr__`
  - To __log or monitor attribute deletions__.
  - To __restrict the deletion of important attributes__.
  - To __perform cleanup actions__ (e.g., releasing resources or closing connections).
  - To __implement proxy behavior__ for managing deletions dynamically.

- Difference Between `__delattr__` and `__delitem__`
  - `__delattr__`:
    - Handles __attribute deletions__ (e.g., `del obj.attr`).
  - `__delitem__`:
    - Handles __item deletions__ (e.g., `del obj[key]` for custom dictionary-like objects).

- __Syntax__
  ```python
  def __delattr__(self, name):
      # Custom logic for deleting an attribute
      ...
  ```

- __Parameters__
  - __`name`__:
    - The name of the attribute to be deleted (as a string).
- __Usage Example__
  ```python
  class Example:

      def __delattr__(self, name):
          print(f"Deleting attribute '{name}'")
          # Use 'super()' to avoid infinite recursion
          super().__delattr__(name)

  obj = Example()
  obj.attr = 42
  print(obj.attr)  # Output: 42
  del obj.attr  # Output: Deleting attribute 'attr'
  ```

- __Key Concepts__
  1. __Custom Behavior During Deletion__:
    - Allows adding logic such as __logging, validation, or restrictions__ before an attribute is deleted.
  2. __Avoid Infinite Recursion__:
    - Using `del self.name` directly inside `__delattr__` will call `__delattr__` again, leading to __infinite recursion__.  
    - Instead, use:
      ```python
      super().__delattr__(name)
      ```
  3. __Works for Both Existing and Missing Attributes__:
    - Unlike `__getattr__`, which only handles __missing attributes__, `__delattr__` is triggered for __all deletions__, even if the attribute exists.

### Examples

1. Logging Deletions
```python
class Logger:

    def __delattr__(self, name):
        print(f"Deleted attribute: {name}")
        super().__delattr__(name)

obj = Logger()
obj.value = 10
del obj.value  # Output: Deleted attribute: value
```

2. Preventing Attribute Deletion
```python
class ReadOnly:

    def __delattr__(self, name):
        raise AttributeError(f"Cannot delete attribute '{name}'")

obj = ReadOnly()
obj.attr = 42
del obj.attr  # Raises AttributeError: Cannot delete attribute 'attr'
```

3. Cleanup Actions
```python
class Resource:

    def __delattr__(self, name):
        if name == "connection":
            print("Closing the connection before deleting...")
        super().__delattr__(name)

res = Resource()
res.connection = "Active"
del res.connection  # Output: Closing the connection before deleting...
```

## `__getattribute__`

- Is a __special or magic method__ used to __retrieve an attribute of an object__.
- Called automatically, whenever an attribute of an object is accessed using dot notation, e.g., `obj.attr`.
- Use with caution, as improper implementation can lead to infinite recursion or unintended behavior.
- __Key Features:__
  1. __Automatic Invocation:__
    - Invoked automatically when an attribute is accessed, like:
      ```python
      obj.attribute
      ```
  2. __Override Default Behavior:__
    - Can be overridden in a custom class to modify how attributes are accessed.
    - Useful for __logging, access control, or validation__.
  3. __Infinite Recursion Warning:__
    - When overriding `__getattribute__`, you must use `super().__getattribute__('attr')` or `object.__getattribute__(self, 'attr')` to avoid __infinite recursion__.
  4. __Lower Priority than `__getattr__`:__
    - If the attribute does __not exist__, `__getattr__` is called __after__ `__getattribute__` fails.

- __Use Cases:__
  - __Logging Access:__
    Track when attributes are accessed.
  - __Dynamic Attribute Handling:__
    Calculate values dynamically rather than storing them.
  - __Validation and Security:__
    Restrict access to specific attributes based on conditions.

- Difference Between `__getattribute__` and `__getattr__`:
  - `__getattribute__`
    - Called for __all attribute access__ (exists or not).
  - `__getattr__`
    - Called __only if the attribute does not exist__.

- __Syntax:__
```python
object.__getattribute__(self, name)
```

- __Parameters:__
  - __`self`__: The instance of the class.  
  - __`name`__: A string representing the name of the attribute being accessed.

- __Returns:__
  - The value of the requested attribute.

### __Examples

```python
class Demo:
    def __init__(self, x):
        self.x = x

    def __getattribute__(self, name):
        print(f"Accessing attribute: {name}")
        return super().__getattribute__(name)

obj = Demo(10)
print(obj.x)
# Accessing attribute: x
# 10
```

### __Example with Both:__

```python
class Test:

    def __getattribute__(self, name):
        print(f"__getattribute__ called for {name}")
        return super().__getattribute__(name)

    def __getattr__(self, name):
        print(f"__getattr__ called for {name}")
        return f"Default value for {name}"

obj = Test()
obj.some_attribute = 42
print(obj.some_attribute)  # Calls __getattribute__
print(obj.missing_attr)    # Calls __getattr__

# __getattribute__ called for some_attribute
# 42
# __getattribute__ called for missing_attr
# __getattr__ called for missing_attr
# Default value for missing_attr
```

Examples

```python
class T:
    
    def __init__(self):
        self.abc = None

    def __getattribute__(self, __name: str) -> Any:
        return __name.upper()

obj = T()
print(f'{obj.abc = }')
```

## `__dir__`

- Called when `dir()` is called on an object.
- Must return a sequence.
- `dir()` converts the returned sequence to a list and sorts it.

## `__getitem__`
- `__getitem__` & `__setitem__` are used for Indexing & Slicing.

Examples

```python
from typing import *

# %%
class T:

    def __call__(self, x):        
        return x * 2
    
    def __getitem__(self, x):
        return x * 2
    
    def f(self, x):
        return x * 2

obj = T()
print(f'{obj(10) =}')
print(f'{obj[10] =}')
print(f'{obj.f(10) =}')
```

## `__setitem__`
- **special method** (also called a **dunder method**) used to define behavior for assigning values to an **item in an object** using the **indexing syntax** (`obj[key] = value`).
- **Key Points**:
  1. **Custom Behavior**: `__setitem__` allows you to define custom behavior when an item is assigned to a key in a custom object.
  2. **Used in Containers**: It is frequently implemented in container-like classes such as dictionaries, lists, or user-defined mappings.
  3. **Works with `collections.abc.MutableMapping`**: When building custom mappings, it is often implemented alongside `__getitem__`, `__delitem__`, and `__iter__`.
- **Important Notes**:
  - Does **not return a value**; it modifies the object in place.
  - Often paired with other dunder methods like `__getitem__` and `__delitem__` to fully implement item access and manipulation functionality.

### **Usage**:
When you write:
```python
obj[key] = value
```

Python internally calls:
```python
obj.__setitem__(key, value)
```

### **Example**:
```python
class CustomDict:
    def __init__(self):
        self.data = {}

    def __setitem__(self, key, value):
        print(f"Setting {key} = {value}")
        self.data[key] = value

    def __getitem__(self, key):
        return self.data[key]

    def __delitem__(self, key):
        del self.data[key]

obj = CustomDict()
obj['name'] = 'Alice'  # Calls __setitem__
print(obj['name'])     # Calls __getitem__
del obj['name']        # Calls __delitem__
# Setting name = Alice
# Alice
```

## `__delitem__`
- A __special or magic method__, used to define the behavior for the `del` statement when applied to an object.
- Allows you to __delete an item__ from an object, typically one that acts like a __collection__ (e.g., a list, dictionary, or custom data structure).  

1. `__delitem__` is part of the __data model__ and can be overridden to define custom deletion behavior.
2. Primarily used in __classes that implement collections or mappings__.
3. If you don't define `__delitem__`, attempting to delete an item may raise a `TypeError`.
4. Often paired with methods like `__getitem__` and `__setitem__` for full item management.

- When `del obj[key]` is called, Python internally calls:
  ```python
  obj.__delitem__(key)
  ```
- Provides a way to __customize item deletion behavior__ for user-defined objects.

### __Syntax__
```python
def __delitem__(self, key):
    # Custom logic to delete the item associated with the key
    ...
```

### __Example 1: Custom Dictionary__

```python
class CustomDict:
    def __init__(self):
        self.data = {}

    def __delitem__(self, key):
        if key in self.data:
            del self.data[key]
        else:
            raise KeyError(f"Key {key} not found!")
# Usage
my_dict = CustomDict()
my_dict.data['a'] = 1
my_dict.data['b'] = 2

del my_dict['a']  # Calls my_dict.__delitem__('a')
print(my_dict.data)  # Output: {'b': 2}
```

### __Example 2: Custom List__

```python
class CustomList:

    def __init__(self, items):
        self.items = items

    def __delitem__(self, index):
        del self.items[index]

# Usage
cl = CustomList([1, 2, 3, 4])
del cl[1]  # Deletes the second item
print(cl.items)  # Output: [1, 3, 4]
```

## `__missing__`

- Called by `dict.__getitem__()` for `dict` subclasses when a key is not present.
- Use it to supply defaults or customize missing-key behavior.

```python
class DefaultDict(dict):
    def __missing__(self, key):
        return f"{key} is missing"

items = DefaultDict(name="Alice")
print(items["age"])  # Output: age is missing
```

## `__len__`

- A __special or dunder (double underscore) method__ used to define the behavior of the built-in `len()` function for custom objects.  
- __Key Notes:__
  - Often used when implementing __collections__ or __container-like__ objects.
  - Objects with `__len__` can also be evaluated in a __boolean context__. If `__len__` returns `0`, the object is considered __False__, otherwise __True__. This behavior is used with the `bool()` function.  

- __Purpose:__
  - Allows an object to specify its "length" or size when `len()` is called on it.

- __Usage:__
  - You can define the `__len__` method inside a class to make the instances of that class compatible with `len()`.

- __Explanation:__
  1. The `__len__` method is implemented inside the `MyList` class.
  2. It returns the length of the `items` attribute, which is a list.
  3. Calling `len(my_list)` internally calls `my_list.__len__()`.

- __Default Behavior:__
  - If a class does __not__ implement the `__len__` method, calling `len()` on its object raises a `TypeError`:
  ```python
  class NoLen:
      pass

  obj = NoLen()
  print(len(obj))  # TypeError: object of type 'NoLen' has no len()
  ```


### __Examples__

```python
class MyList:
    def __init__(self, items):
        self.items = items

    def __len__(self):
        return len(self.items)
# Create an instance
my_list = MyList([1, 2, 3, 4])
# Use len() on the instance
print(len(my_list))  # Output: 4
```

```python
class MyContainer:
    def __len__(self):
        return 0

c = MyContainer()
print(bool(c))  # Output: False
```

## `__bool__`

- Called to implement truth value testing and `bool()`.
- Should return `True` or `False`.
- If `__bool__()` is not defined, Python calls `__len__()` if it exists.
- If a class defines neither `__bool__()` nor `__len__()`, all instances are considered true.

## `__length_hint__`

- Called by `operator.length_hint()`.
- Returns an estimated length for an object, which may be greater or less than the actual length.
- The result must be an integer greater than or equal to zero.
- Returning `NotImplemented` is treated the same as not defining `__length_hint__()`.

## `__get__`

- The `__get__` method in Python is part of the __descriptor protocol__, which is used to customize how attributes are accessed in objects.
- Allows you to define __managed attributes__—attributes whose access and modification behavior can be controlled.
- The `__get__` method is part of Python's __descriptor protocol__ and provides a way to customize attribute access.
- Particularly useful in __properties__, __ORM frameworks__, and __data validation systems__ by controlling attribute retrieval logic dynamically.

- __Descriptor Protocol Methods:__
  1. __`__get__(self, instance, owner)`__
      - Controls how the attribute is retrieved.  
  2. __`__set__(self, instance, value)`__
      - Controls how the attribute is set.  
  3. __`__delete__(self, instance)`__
      - Controls how the attribute is deleted.  

- Signature of `__get__`
  ```python
  def __get__(self, instance, owner):
      ...
  ```

- __`self`__
  - The descriptor instance.  
- __`instance`__
  - The instance of the class that owns the descriptor (or `None` if accessed through the class itself).  
- __`owner`__
  - The owner class where the descriptor is defined.  

- __Key Observations:__
  1. __Instance Access:__  
    - When `obj.x` is accessed, the `__get__` method is invoked.  
    - `instance` points to `obj`, and `owner` points to `MyClass`.
  2. __Class Access:__
    ```python
    print(MyClass.x)
    ```
    - `instance` is `None` when accessed directly through the class, allowing behavior based on the context.
  3. __Customization:__
    - You can implement logic to compute values dynamically or enforce rules when accessing attributes.

- __Use Cases:__
  1. __Property-like Behavior:__
    ```python
    class Celsius:

        def __init__(self, temp):
            self._temp = temp

        def __get__(self, instance, owner):
            return instance._temp * 9 / 5 + 32  # Convert to Fahrenheit

    class Temperature:
        temp = Celsius(25)

    t = Temperature()
    print(t.temp)  # Outputs Fahrenheit value
    ```
  2. __Logging Attribute Access:__
    - Useful for debugging or tracking attribute access.
  3. __Data Validation:__
    - Ensure values meet certain conditions when accessed or modified.

### Examples

```python
class Descriptor:

    def __get__(self, instance, owner):
        print(f"Accessing attribute through {instance}")
        return 42  # Example value

class MyClass:
    x = Descriptor()  # Descriptor instance

obj = MyClass()
print(obj.x)  # Accesses the descriptor

# Accessing attribute through <__main__.MyClass object at 0x...>
# 42
```

```python
class D:
    def __get__(self, instance, owner):
        return 'D.__get__'

class T:
    abc = D()

obj = T()
print(f'{obj.abc = }')
```

## `__set__`
- Part of the __descriptor protocol__, which allows customization of attribute access.
- It's primarily used in __descriptors__—objects that define how attributes of other classes behave.
- __Key Points:__
  1. `__set__` is invoked automatically when an attribute assignment is made (e.g., `obj.attr = value`).
  2. Descriptors are often used to enforce __validation__, __type checking__, and __computed properties__.
  3. The attribute defined in the class (`attr` in the example) acts as a __managed attribute__.
  4. If the `__set__` method is omitted, the descriptor is __read-only__.

- __Common Use Cases:__
  - __Type Validation:__ Ensure values meet specific criteria.  
  - __Lazy Evaluation:__ Compute values on demand.  
  - __Property Management:__ Replace `@property` for reusable logic.  
  - __ORMs and Data Models:__ Automatically manage data types and relationships.

- __Descriptor Protocol Overview:__
  - A descriptor is any object that implements one or more of the following methods:
  - `__get__(self, instance, owner)` – Called when the attribute is accessed.  
  - `__set__(self, instance, value)` – Called when the attribute is assigned a value.  
  - `__delete__(self, instance)` – Called when the attribute is deleted.  

- __Purpose:__
  - Controls behavior when a value is assigned to an attribute.  
- __Syntax:__
  ```python
  def __set__(self, instance, value):
      # Custom logic for setting a value
    ...
  ```
- __Parameters:__
  - `self`: The descriptor object itself.
  - `instance`: The instance of the class where the descriptor is used.
  - `value`: The value being assigned to the attribute.

### Examples

```python
class Descriptor:

    def __init__(self):
        self._value = None

    def __get__(self, instance, owner):
        return self._value

    def __set__(self, instance, value):
        if not isinstance(value, int):  # Example validation
            raise ValueError("Only integers are allowed!")
        self._value = value

class MyClass:
    attr = Descriptor()

obj = MyClass()
obj.attr = 10  # Calls Descriptor.__set__()
print(obj.attr)  # Calls Descriptor.__get__()

try:
    obj.attr = "hello"  # Raises ValueError
except ValueError as e:
    print(e)

# 10
# Only integers are allowed!
```


## `__delete__`
- A special method used in __descriptors__.
- It allows custom behavior when an attribute is __deleted__ from an object using the `del` statement.
- This method __only applies to descriptors__ and __not regular class attributes__.
- For regular attributes, the `__delattr__()` method on the object or class is called instead.

- __Use Cases__
  1. __Custom Cleanup Logic__:
      - Perform cleanup tasks when an attribute is deleted.
  2. __Managed Attributes__:
      - Control attribute behavior, such as deleting related database entries or removing cached values.
  3. __Access Control__:
      - Enforce permissions by disallowing deletions for certain attributes.

- __Descriptors in Python__
  - A __descriptor__ is a class that implements any of the following methods:
  - `__get__(self, instance, owner)` - Called when the attribute is __accessed__.
  - `__set__(self, instance, value)` - Called when the attribute is __assigned a value__.
  - `__delete__(self, instance)` - Called when the attribute is __deleted__ using `del`.

- __How `__delete__` Works__
  - The `__delete__` method is part of the __descriptor protocol__. It is invoked when the `del` statement is executed on an attribute that uses the descriptor.
    ```python
    class Descriptor:
        def __delete__(self, instance):
            print(f"Deleting attribute from {instance}")

    class Example:
        attr = Descriptor()

    obj = Example()
    del obj.attr  # Triggers Descriptor.__delete__
    # output:
    # Deleting attribute from <__main__.Example object at 0x...>
    ```

## `__slots__`
- `__slots__` reserves storage for a fixed set of instance attributes.
- Defining slots prevents automatic creation of `__dict__` and `__weakref__` for each instance unless they are explicitly included in `__slots__`.
- Without `__dict__`, instances cannot receive new attributes outside the declared slot names.
- Without `__weakref__`, slotted instances do not support weak references.
- Slots are implemented at the class level by creating descriptors for each slot name.
- Class attributes cannot provide default values for slotted instance variables because they would overwrite the slot descriptors.

```python
class Point:
    __slots__ = ("x", "y")

    def __init__(self, x, y):
        self.x = x
        self.y = y
```

## `__iter__`, `__next__`

- Iterable Objects.

```python
from typing import Sequence, Generator

class GeneratorClass:

    def __init__(self, sequence: Sequence[int]):
        self.sequence = sequence
        print(type(self))

    def __iter__(self):
        for i in self.sequence:
            yield i

for i in GeneratorClass([1, 2, 3, 4, 5]):
    print(i)

class Squares:

    # Save state when created
    def __init__(self, start, stop):
        self.value = start - 1
        self.stop  = stop

    # Get iterator object on iter
    def __iter__(self):
        return self

    # Return a square on each iteration
    def __next__(self):
        # Also called by next built-in
        if self.value == self.stop:
            raise StopIteration
        self.value += 1
        return self.value ** 2

for i in Squares(1, 5):# for calls iter, which calls __iter__
    print(i) # Each iteration calls __next__
```

## `__reversed__`
- Called by `reversed()` to implement reverse iteration.
- Should return a new iterator object that yields items in reverse order.
- If `__reversed__()` is not defined, `reversed()` can fall back to the sequence protocol using `__len__()` and `__getitem__()`.

## `__contains__`
- Called to implement `in` and `not in`.
- Should return `True` if the item is in the object, otherwise `False`.
- For mappings, membership should usually check keys rather than values.
- If `__contains__()` is not defined, Python tries iteration with `__iter__()`, then the older sequence protocol with `__getitem__()`.

## `__bytes__()`
- Called by bytes to compute a byte-string representation of an object. 
- This should return a bytes object.

## `__format__()`
- Called by the format() built-in function, and by extension, evaluation of formatted string literals and the `str.format()` method, to produce a “formatted” string representation of an object. 
- The format_spec argument is a string that contains a description of the formatting options desired. 
- The interpretation of the format_spec argument is up to the type implementing `__format__()`, however most classes will either delegate formatting to one of the built-in types, or use a similar formatting option syntax.
- See Format Specification Mini-Language for a description of the standard formatting syntax.
- The return value `must be` a `string` object.
- Changed in version 3.4: The `__format__` method of object itself raises a `TypeError` if passed any non-empty string.
- Changed in version 3.7: `object.__format__(x, '')` is now equivalent to `str(x)` rather than `format(str(x), '')`.


## `__lt__(self, other)`
## `__le__(self, other)`
## `__eq__(self, other)`
## `__ne__(self, other)`
## `__gt__(self, other)`
## `__ge__(self, other)`
- These are the so-called “rich comparison” methods. 
  - The correspondence between operator symbols and method names is as follows: 
  - `x<y calls x.__lt__(y), x<=y calls x.__le__(y), x==y calls x.__eq__(y), x!=y calls x.__ne__(y), x>y calls x.__gt__(y)`, and `x>=y` calls `x.__ge__(y)`.
- A rich comparison method may return the singleton NotImplemented if it does not implement the operation for a given pair of arguments. 
  - By convention, False and True are returned for a successful comparison. 
  - However, these methods can return any value, so if the comparison operator is used in a Boolean context (e.g., in the condition of an if statement), Python will call `bool()` on the value to determine if the result is `true` or `false`.
- By default, object implements `__eq__()` by using is, returning NotImplemented in the case of a false comparison: True if `x is y else NotImplemented`. 
  - For `__ne__()`, by default it delegates to `__eq__()` and inverts the result unless it is NotImplemented. 
  - There are no other implied relationships among the comparison operators or default implementations; 
    - For example, the truth of `(x<y or x==y)` does not imply `x<=y`. 
      - To automatically generate ordering operations from a single root operation, see `functools.total_ordering()`.
- See the paragraph on `__hash__()` for some important notes on creating hashable objects which support custom comparison operations and are usable as dictionary keys.
- There are no swapped-argument versions of these methods (to be used when the left argument does not support the operation but the right argument does); 
  - rather, `__lt__()` and `__gt__()` are each other’s reflection, `__le__()` and `__ge__()` are each other’s reflection, and `__eq__()` and `__ne__()` are their own reflection. 
  - If the operands are of different types, and right operand’s type is a direct or indirect subclass of the left operand’s type, the reflected method of the right operand has priority, otherwise the left operand’s method has priority. 
  - Virtual subclassing is not considered.

## `__hash__(self)`
- Called by `hash()` and by hashed collections such as `set`, `frozenset`, and dictionary keys.
- Must return an integer.
- Objects that compare equal must have the same hash value.
- A common implementation is to hash a tuple of the values that participate in equality:
  ```python
  def __hash__(self):
      return hash((self.name, self.nick, self.color))
  ```
- If a class does not define `__eq__()`, it usually should not define `__hash__()` either.
- If a class defines `__eq__()` but not `__hash__()`, Python sets `__hash__ = None`, making instances unhashable.
- Mutable objects that implement value-based equality should usually not implement `__hash__()`, because changing the values could move the object to the wrong hash bucket.
- If a subclass overrides `__eq__()` and needs to keep a parent hash implementation, set it explicitly:
  ```python
  __hash__ = ParentClass.__hash__
  ```
- If a class wants to suppress hash support, set:
  ```python
  __hash__ = None
  ```


<!-- ## Membership: \__contains__, \__iter__, \__getitem__ -->

<!-- ## Right-Side and In-Place Uses: \__radd__ & \__iadd__ -->

<!-- ## Call Expressions: \__call__ -->

<!-- ## Comparisons: \__lt__, \__gt__ & Others -->

<!-- ## Boolean Tests: \__bool__ & \__len__ -->


# API Design Patterns

>> The best way to structure projects is to progressively reorganize it from a flat to a modular structure as your service complexity grows.

>> Remember, if you cant justify the file structure in your codebase to another developer, its time to reconsider your structure.

## Flat Structure
Refs
- Building Generative AI Services with FastAPI - p.56

```sh
flat-microservice
├── api
│   ├── services.py
│   ├── db.py
│   ├── models.py
│   ├── routers.py
│   ├── lifespan.py
│   └── main.py
├── tests
│   ├── conftest.py
│   ├── test_services.py
│   ├── test_db.py
│   ├── test_models.py
│   ├── test_routers.py
│   └── test_lifespan.py
├── Dockerfile
├── Dockerfile-dev
├── pyproject.toml
├── .env
└── .gitignore
```
- A flat structure is one in which the application files remain at the root of your project with no nested directories. 
- You may group all your files under a single directory for better organization.

- The main idea here is to keep all similar code in modules and placed together near the root of your project. 
- For instance, put all your database models in models.py or your endpoints in routes.py.

- Its the most common project structure is flat due to its simplicity and ease of use. 
- This structure is often great for building the first version of a service or a tiny microservices.

- The simplicity allows you to focus on the development rather than the structure.
- Is hard to maintain as your project grows in complexity.

## Nested Structure

Refs
- Building Generative AI Services with FastAPI - p.58

```sh
nested-microservice
├── api
│    ├── main.py
│    ├── dependencies.py
│    ├── db.py
│    ├── lifespan.py
│    └── services
│    │   ├── users.py
│    │   └── profiles.py
│    └── models
│    │   ├── users.py
│    │   └── profiles.py
│    └── routers
│        ├── users.py
│        └── profiles.py
├── Dockerfile
├── Dockerfile-dev
├── pyproject.toml
├── .env
├── .gitignore
└── tests
    ├── __init__.py
    ├── conftest.py
    ├── coverage_report/*
    │── test_lifespan.py
    ├── services
    │   ├── __init__.py
    │   ├── conftest.py
    │   └── test_<service_filename>.py
    ├── models
    │   ├── __init__.py
    │   ├── conftest.py
    │   └── test_<model_filename>.py
    └── routers
        ├── __init__.py
        ├── conftest.py
        └── test_<router_filename>.py

```
- Is loosely coupled.
- Group all modules under a package that are similar in nature irrespective of the feature supported.
- Is recommended for larger projects by the FastAPI docs.
- These are loosely coupled modules that contain similar logic for different entities in your project.
    - For instance, the `models` pkg may contain `users` and `profiles` db models.

*Downsides to this structure*
Ambiguous coupling of modules.
- Changes in one module can cascade into other modules.
- can become difficult to understand the cascading effect of new changes. 
- Over time, it can be challenging to maintain and change the code without performing many updates everywhere else.
- This is referred to as **shotgun updates**.
    - Shotgun updates in the context of software development are when its challenging to maintain and change code without performing many updates everywhere else.

**When to use this structure**
- Smaller applications where module coupling management wont be a concern. 
**When NOT to use this structure**
- If you expect difficulty managing module coupling;
- or expect to deal with a large application, its recommended to use a `modular structure`.


## Modular Structure

Refs
- Building Generative AI Services with FastAPI - p.59

```sh
modular-microservice
├── api
│   └── modules
│   │   ├── auth
│   │   │   ├── routers.py
│   │   │   ├── models.py
│   │   │   ├── dependencies.py
│   │   │   ├── guards.py
│   │   │   ├── services.py
│   │   └── users
│   │   │   ├── router.py
│   │   │   ├── models.py
│   │   │   ├── dependencies.py
│   │   │   ├── services.py
│   │   │   ├── mappers.py
│   │   │   ├── pipes.py
│   │   └── profiles
│   └── routers
│   │   └── users.py
│   └── providers
│   │   └── email.py
│   │   └── stripe.py
│   ├── settings.py     # global configs
│   ├── middlewares.py  # global middleware
│   ├── models.py       # global models
│   ├── exceptions.py   # global exceptions
│   └── main.py
├── Dockerfile
├── Dockerfile-dev
├── pyproject.toml
├── .env
├── .gitignore
└── tests
    ├── __init__.py
    ├── conftest.py
    ├── coverage_report/*
    ├── deps
    │   ├── __init__.py
    │   ├── conftest.py
    │   └── test_<dep_filename>.py
    ├── routers
    │   ├── __init__.py
    │   ├── conftest.py
    │   └── test_<router_filename>.py
    ├── schemas
    │   ├── __init__.py
    │   ├── conftest.py
    │   └── test_<schema_filename>.py
    ├── services
    │   ├── __init__.py
    │   ├── conftest.py
    │   └── test_<service_filename>.py
    └── test_other.py
```

- Popularized by the Netflix Dispatch FastAPI project is similar to the nested structure because you can place multiple modules within a package and subpackages.
- However, the core difference is in how you organize your project.
- In the modular structure, modules that are closely related and refer to a specific domain are grouped together.
- This approach differs from the previously mentioned nested structure.
- An example could be the users package that contains user schemas, database services, dependencies and routers.
- In modular project structure like the one shown in Example 2-8, you bring together closely interconnected components based on a feature or a global system they implement 
    - (e.g., authentication, payment processing, notifications, etc.) or the resource they interact with (e.g., users, profiles, messages, etc).
- This kind of encapsulation eliminates any uncertainty regarding the couplings in your code, resulting in improved scalability and maintainability.
- If you need to include more features, you can create a new package that contains all the necessary code.
- Similarly, if you need to modify or delete code, you can easily determine where the changes should be made and expect how they will impact other parts of the code.
- This is possible because the structure of the codebase is transparent and well-encapsulated, making it clear where different components are connected.


## Onion/Layered Application Design Pattern
Refs
- Building Generative AI Services with FastAPI - p.62
- Can be implemented in the `nested` and `modular` project structures.
- Influenced `Nest.js`
- Its called the `onion` as the layers build upon each other, with the domain model at the center, surrounded by layers of increasing abstraction promoting testability, maintainability, and flexibility in maintaining your services.
- The main idea behind this pattern is the dependency inversion principle, which states that high-level modules shouldn't directly depend on the implementation of low-level modules but declare what they need from low level modules by leveraging FastAPIs dependency system. 
    - The dependency system then injects the output of the low-level modules to avoid coupling between layers.


1. API routers
2. Controllers/route handlers
3. Services/providers
4. Repositories (data adapters)
5. Schemas/models
6. Middleware
7. Dependencies
8. Pipes
9. Mappers
10. Exception filters
11. Guards


Example project structure
```sh
api-<name>
├── src
│   ├── __init__.py
│   ├── lifespan.py         #lifespan class called `class lifespan`
│   ├── logs.py             # dict config logger
│   ├── main.py             #create_app() entrypoint as factory function
│   ├── middleware.py       # custom middleware classes implemented in main.py
│   ├── db.py
│   ├── settings.py      
│   ├── dependencies        #Global Dependency functions
│   │   ├── __init__.py
│   │   ├── db.py
│   │   ├── messaging.py
│   │   └── settings.py     #Global settings dependency function for easy testing via dependency override.
│   ├── modules
│   │   ├── __init__.py
│   │   ├── auth
│   │   │   ├── __init__.py
│   │   │   ├── dependencies
│   │   │   │   ├── __init__.py
│   │   │   │   ├── prefect_client.py
│   │   │   │   ├── principal.py
│   │   │   │   ├── application.py
│   │   │   │   ├── authorization.py
│   │   │   │   ├── domain.py
│   │   │   │   ├── keycloak_gateway.py
│   │   │   │   └── strategies.py
│   │   │   ├── models
│   │   │   │   ├── __init__.py
│   │   │   │   ├── base.py
│   │   │   │   ├── mixins.py
│   │   │   │   └── models.py
│   │   │   ├── repository
│   │   │   │   ├── __init__.py
│   │   │   │   ├── principal.py
│   │   │   │   ├── application.py
│   │   │   │   ├── authorization.py
│   │   │   │   └── domain.py
│   │   │   ├── routers
│   │   │   │   ├── auth.py
│   │   │   │   └── __init__.py
│   │   │   ├── schema
│   │   │   │   ├── __init__.py
│   │   │   │   └── schemas.py
│   │   │   └── services
│   │   │       ├── __init__.py
│   │   │       ├── prefect_client.py
│   │   │       ├── principal.py
│   │   │       ├── application.py
│   │   │       ├── authorization.py
│   │   │       ├── domain.py
│   │   │       ├── keycloak_gateway.py
│   │   │       └── strategies.py
│   │   ├── gmail_api
│   │   │   ├── __init__.py
│   │   │   ├── dependencies
│   │   │   │   └── __init__.py
│   │   │   ├── models
│   │   │   │   └── __init__.py
│   │   │   ├── repository
│   │   │   │   └── __init__.py
│   │   │   ├── routers
│   │   │   │   ├── gmail.py
│   │   │   │   └── __init__.py
│   │   │   ├── schema
│   │   │   │   └── __init__.py
│   │   │   └── services
│   │   │       └── __init__.py
│   │   ├── keycloak_api
│   │   │   ├── __init__.py
│   │   │   ├── dependencies
│   │   │   │   ├── __init__.py
│   │   │   │   └── ...
│   │   │   ├── models
│   │   │   │   ├── __init__.py
│   │   │   │   └── ...
│   │   │   ├── repository
│   │   │   │   ├── __init__.py
│   │   │   │   └── ...
│   │   │   ├── routers
│   │   │   │   ├── __init__.py
│   │   │   │   └── tenant.py
│   │   │   ├── schema
│   │   │   │   ├── __init__.py
│   │   │   │   └── ...
│   │   │   └── services
│   │   │       ├── __init__.py
│   │   │       └── kc_broker.py
│   │   ├── maps_api
│   │   │   ├── __init__.py
│   │   │   ├── dependencies
│   │   │   │   ├── __init__.py
│   │   │   │   └── ...
│   │   │   ├── models
│   │   │   │   ├── __init__.py
│   │   │   │   └── ...
│   │   │   ├── repository
│   │   │   │   ├── __init__.py
│   │   │   │   └── ...
│   │   │   ├── schema
│   │   │   │   ├── __init__.py
│   │   │   │   └── ...
│   │   │   └── services
│   │   │       ├── __init__.py
│   │   │       └── ...
│   │   ├── prefect_api
│   │   │   ├── __init__.py
│   │   │   ├── dependencies
│   │   │   │   ├── __init__.py
│   │   │   │   └── ...
│   │   │   ├── models
│   │   │   │   ├── __init__.py
│   │   │   │   └── ...
│   │   │   ├── repository
│   │   │   │   ├── __init__.py
│   │   │   │   └── ...
│   │   │   ├── routers
│   │   │   │   ├── __init__.py
│   │   │   │   └── prefect_gateway.py
│   │   │   ├── schema
│   │   │   │   ├── __init__.py
│   │   │   │   └── ...
│   │   │   └── services
│   │   │       ├── __init__.py
│   │   │       └── ...
│   │   ├── voter
│   │   │   ├── __init__.py
│   │   │   ├── dependencies
│   │   │   │   ├── __init__.py
│   │   │   │   ├── address_geo.py
│   │   │   │   ├── address_mail.py
│   │   │   │   ├── address_opponent.py
│   │   │   │   ├── address.py
│   │   │   │   ├── address_unit.py
│   │   │   │   ├── charts.py
│   │   │   │   ├── contact_history.py
│   │   │   │   ├── issue.py
│   │   │   │   ├── note.py
│   │   │   │   ├── opponent.py
│   │   │   │   ├── voter_issue.py
│   │   │   │   ├── voter_phone_email.py
│   │   │   │   ├── voter.py
│   │   │   │   ├── voter_voted.py
│   │   │   │   └── ...
│   │   │   ├── models
│   │   │   │   ├── __init__.py
│   │   │   │   ├── base.py
│   │   │   │   ├── mixins.py
│   │   │   │   ├── models.py
│   │   │   │   └── ...
│   │   │   ├── repository
│   │   │   │   ├── __init__.py
│   │   │   │   ├── address_unit.py
│   │   │   │   ├── voter.py
│   │   │   │   └── ...
│   │   │   ├── routers
│   │   │   │   ├── __init__.py
│   │   │   │   ├── address_geo.py
│   │   │   │   ├── address_mail.py
│   │   │   │   ├── address_opponent.py
│   │   │   │   ├── address.py
│   │   │   │   ├── address_unit.py
│   │   │   │   ├── chart.py
│   │   │   │   ├── contact_history.py
│   │   │   │   ├── email_form.py
│   │   │   │   ├── issue.py
│   │   │   │   ├── note.py
│   │   │   │   ├── opponent.py
│   │   │   │   ├── voter_issue.py
│   │   │   │   ├── voter_phone_email.py
│   │   │   │   ├── voter.py
│   │   │   │   ├── voter_voted.py
│   │   │   │   └── ...
│   │   │   ├── schema
│   │   │   │   ├── __init__.py
│   │   │   │   ├── address_location.py
│   │   │   │   ├── address_mail.py
│   │   │   │   ├── address.py
│   │   │   │   ├── base.py
│   │   │   │   ├── contact_history.py
│   │   │   │   ├── dashboard.py
│   │   │   │   ├── issue.py
│   │   │   │   ├── note.py
│   │   │   │   ├── opponent.py
│   │   │   │   ├── voter_phone_email.py
│   │   │   │   ├── voter.py
│   │   │   │   ├── voter_voted.py
│   │   │   │   └── ...
│   │   │   └── services
│   │   │       ├── __init__.py
│   │   │       ├── errors.py
│   │   │       ├── voter_voted.py
│   │   │       ├── voter.py
│   │   │       └── ...
│   │   └── youtube_api
│   │       ├── __init__.py
│   │       ├── dependencies
│   │       │   ├── __init__.py
│   │       │   └── ...
│   │       ├── models
│   │       │   ├── __init__.py
│   │       │   └── ...
│   │       ├── repository
│   │       │   ├── __init__.py
│   │       │   └── ...
│   │       ├── routers
│   │       │   ├── __init__.py
│   │       │   └── youtube.py
│   │       ├── schema
│   │       │   ├── __init__.py
│   │       │   └── ...
│   │       └── services
│   │           ├── __init__.py
│   │           └── ...
│   ├── repository
│   │   ├── __init__.py
│   │   ├── base.py
│   │   ├── unit_of_work.py
│   │   └── ...
│   └── services
│       ├── __init__.py
│       ├── email_service.py
│       └── ...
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



## Repository Pattern

- https://martinfowler.com/articles/injection.html
- https://www.cosmicpython.com/book/chapter_02_repository
- Building Generative AI Services with FastAPI - p.275

```sh
api
├── main.py                    # singleton implemented in lifespan
├── deps
│   ├── auth.py        
│   └── database.py
├── lib
│   ├── location_repository.py # encapsulates db queries
│   └── location_service.py    # "services" implement facade pattern
├── routers
│   └── locations.py
└── schemas
    └── locations.py
```

## Ports & Adapters
ref
- Architecture patterns in python p.90

__Summary__
- `Port` is the interface between the application and what we wish to abstract away.
    - Defining ports can be harder than adapters.
    - If your using an `abc.ABC`, then thats the port.
    - If not, the port is the duck type your adapters conform to 
        - and that your core application expects—the function and method names in use, and their argument names and types
- `Adapter` is the implementation behind that interface or abstraction.
- `AbstractRepository` is the port, and
- `SqlAlchemyRepository` and FakeRepository are the adapters.


## Unit of Work Pattern
- https://www.cosmicpython.com/book/chapter_06_uow

## CQRS
**Refs**
- https://www.cosmicpython.com/book/chapter_12_cqrs
- https://algomaster.io/learn/system-design/cqrs


- Used for `Event-Driven` architectures.

# Behavioral Pattern

- https://en.wikipedia.org/wiki/Software_design_pattern

## Strategy / Policy Pattern
- https://en.wikipedia.org/wiki/Strategy_pattern


## Fluent Interface

## Chain of Responsibility

```python
class EndHandler(object):

    def __init__(self):
        pass

    def handle_request(self, request):
        pass

class Handler1(object):

    def __init__(self):
        self.next_handler = EndHandler()

    def handle_request(self, request):
        self.next_handler.handle_request(request)

def main(request):
    concrete_handler = Handler1()
    concrete_handler.handle_request(request)

if __name__ == "__main__":
    request = 'qwerty'
    main(request)
```

```python
class Dispatcher(object):

    def __init__(self, handlers=[]):
        self.handlers = handlers

        def handle_request(self, request):
            for handler in self.handlers:
                request = handler(request)
            return request
```

## Iterator

- https://en.wikipedia.org/wiki/Iterator_pattern

```python
import abc

class Iterator(metaclass=abc.ABCMeta):

    @abc.abstractmethod
    def has_next(self): pass
    
    @abc.abstractmethod
    def next(self): pass

class Container(metaclass=abc.ABCMeta):

    @abc.abstractmethod
    def getIterator(self): pass

class MyListIterator(Iterator):

    def __init__(self, my_list):
        self.index = 0
        self.list = my_list.list

    def has_next(self):
        return self.index < len(self.list)

    def next(self):
        self.index += 1
        return self.list[self.index - 1]

class MyList(Container):

    def __init__(self, *args):
        self.list = list(args)

    def getIterator(self):
        return MyListIterator(self)

if __name__ == "__main__":
    my_list = MyList(1, 2, 3, 4, 5, 6)
    my_iterator = my_list.getIterator()
    while my_iterator.has_next():
        print('next-->')
        print(my_iterator.next())
```



## Observer
- The __Observer Pattern__ is a __behavioral design pattern__ that defines a __one-to-many dependency__ between objects.
- When one object (the __subject__) changes its state, all its dependent objects (__observers__) are notified and updated automatically.
- This pattern is commonly used in scenarios such as event handling systems, notification services, and GUI frameworks.
- This pattern is supported natively in Python with modules like *`observer`* in *`rx`* (ReactiveX) or *`Observer`* classes from frameworks like *Django Signals*.

### __Key Components__
1. __Subject (Observable):__  
   - Maintains a list of observers.  
   - Provides methods to add, remove, and notify observers.
2. __Observer:__  
   - Defines an interface for objects that should be notified of changes in the subject.  
   - Implements an `update()` method to respond to notifications.  

### __Example__
```python
# Observer Interface
class Observer:

    def update(self, message: str):
        pass

# Subject (Observable)
class Subject:

    def __init__(self):
        self._observers = []  # List of observers

    def attach(self, observer: Observer):
        """Attach an observer."""
        self._observers.append(observer)

    def detach(self, observer: Observer):
        """Detach an observer."""
        self._observers.remove(observer)

    def notify(self, message: str):
        """Notify all observers."""
        for observer in self._observers:
            observer.update(message)

# Concrete Observer
class ConcreteObserver(Observer):

    def __init__(self, name: str):
        self._name = name

    def update(self, message: str):
        """Receive update from subject."""
        print(f"{self._name} received message: {message}")

# Client code
subject = Subject()
# Create observers
observer1 = ConcreteObserver("Observer 1")
observer2 = ConcreteObserver("Observer 2")
# Attach observers to the subject
subject.attach(observer1)
subject.attach(observer2)
# Notify observers
subject.notify("Subject state has changed!")
# Detach one observer and send another notification
subject.detach(observer1)
subject.notify("Another change occurred!")
```

### Output
```python
Observer 1 received message: Subject state has changed!
Observer 2 received message: Subject state has changed!
Observer 2 received message: Another change occurred!
```

### __Key Features:__
1. __Decoupling__
    - Observers and subjects are loosely coupled. Subjects don't need to know the concrete implementation of observers.  
2. __Scalability__
    - New observers can be added easily without modifying existing code.  
3. __Event Handling__
    - Frequently used in GUIs, logging systems, and real-time updates.  

Examples
```python
class ConcreteObserver(object):

    def update(self, observed):
        print("Observing: {}".format(observed))

class Observable(object):

    def __init__(self):
        self.callbacks = set()
        self.changed = False

    def register(self, callback):
        self.callbacks.add(callback)

    def unregister(self, callback):
        self.callbacks.discard(callback)

    def unregister_all(self):
        self.callbacks = set()
```








# Creational Patterns

- https://en.wikipedia.org/wiki/Software_design_pattern

## Singleton Pattern
refs:
- https://www.youtube.com/watch?v=p_UQ7tzUFLo&t=488s

- The __Singleton__ is a design pattern that ensures a class has __only one instance__ and provides a __global point of access__ to that instance.
- Often used to manage shared resources, such as;
    - database connections
    - configurations, 
    - or logging services.
- This design pattern is simple yet powerful, especially when managing shared resources in multithreaded environments.

### __Key Features:__
1. Single Instance:
    - Only one instance of the class exists.
2. Global Access Point:
    - The instance can be accessed globally.
3. Lazy Initialization:
    - The instance is created only when it is required.

### __Example Implementation in Python:__

```python
class Singleton:
    _instance = None  # Class-level attribute to hold the instance

    def __new__(cls, *args, **kwargs):
        # Check if an instance already exists
        if cls._instance is None:
            # Create and store the instance
            cls._instance = super(Singleton, cls).__new__(cls, *args, **kwargs)
        return cls._instance

# Usage:
singleton1 = Singleton()
singleton2 = Singleton()
print(singleton1 is singleton2)  # Output: True
```

### __Explanation:__

1. `_instance`:
    - A class variable that holds the single instance of the class.
2. `__new__`:
    - A special method that controls object creation. It ensures that a new instance is created only if it does not already exist.
3. Return the same instance: If an instance already exists, it simply returns that instance instead of creating a new one.

### __Alternate Implementation (Using Decorators):__

```python
def singleton(cls):
    instances = {}

    def get_instance(*args, **kwargs):
        if cls not in instances:
            instances[cls] = cls(*args, **kwargs)
        return instances[cls]
    return get_instance

@singleton
class Logger:

    def __init__(self):
        self.log = []

    def add_log(self, message):
        self.log.append(message)

logger1 = Logger()
logger2 = Logger()

logger1.add_log("Log 1")
logger2.add_log("Log 2")

print(logger1.log)  # ['Log 1', 'Log 2']
print(logger1 is logger2)  # True
```

### __Key Use Cases:__

1. Database Connections:
    - Managing a single connection to avoid conflicts and excessive resource usage.
2. Configuration Managers:
    - Ensuring consistent configuration across the application.
3. Logging Frameworks:
    - Maintaining a unified log across multiple parts of the application.
4. Caching Mechanisms:
    - Storing shared data without recreating instances.

Examples

```python
class SingletonObject(object):

    class __SingletonObject():

        def __init__(self):
            self.val = None

        def __str__(self):
            return "{0!r} {1}".format(self, self.val)
        # the rest of the class definition will follow here, as per the previous logging script

    instance = None
    def __new__(cls):
        if not SingletonObject.instance:
            SingletonObject.instance = SingletonObject.__SingletonObject()
        return SingletonObject.instance

    def __getattr__(self, name):
        return getattr(self.instance, name)

    def __setattr__(self, name):
        return setattr(self.instance, name)

so = SingletonObject()
```

The example of a basic *Singleton* pattern using the `__new__` dunder method is shown below (2:04 - 2:57). 
This implementation ensures that only one instance of the `Config` class is created by checking if an instance already exists before returning it.

```python
class Config:
    _instance = None

    def __new__(cls):
        if cls._instance is None:
            cls._instance = super().__new__(cls)
        return cls._instance

    def __init__(self):
        self.database_url = "..."
        self.debug = True
```
**Key points about this implementation:**
*   **`_instance` class variable:** This stores the single reference to the shared object (2:07).
*   **`__new__` override:** This method is the entry point for object creation, allowing you to intercept requests and return the existing instance instead of creating a new one (2:32).
*   **The Problem:** The host explains that this introduces **invisible coupling** and **global shared state**, which makes code harder to test and maintain (3:44 - 4:36).



In the video, *ArjanCodes* demonstrates a generic implementation of the **Singleton** pattern using a **metaclass**. 
This approach allows you to reuse the logic across multiple classes (5:51 - 6:30).
**Metaclass Singleton Implementation:**

```python
class Singleton(type):
    _instances = {}

    def __call__(cls, *args, **kwargs):
        if cls not in cls._instances:
            cls._instances[cls] = super().__call__(*args, **kwargs)
        return cls._instances[cls]

class Config(metaclass=Singleton):
    pass
```
**Key takeaways:**
* **Metaclass (`type` subclass):** By overriding the `__call__` method, the metaclass controls the instantiation process of any class that uses it (6:05).
* **Instance Dictionary:** The `_instances` dictionary stores the unique instance for each class, ensuring only one is created (6:01).
* **Limitation:** As noted in the video (6:48 - 7:20), this is not entirely bulletproof in Python, as developers can still manually circumvent the pattern by calling the `__new__` method directly.


### Thread Safe Singlton Example
```python
from __future__ import annotations
import threading
from typing import Any

class ThreadSafe(type):
    _instances: dict[type, Any] = {}
    _locks: dict[type, threading.Lock] = {}
    _global_lock = threading.Lock()  # protects _locks map creation

    def __call__(cls, *args, **kwargs):
        # Fast path: already created
        if cls in cls._instances:
            return cls._instances[cls]

        # Ensure a per-class lock exists
        with cls._global_lock:
            lock = cls._locks.setdefault(cls, threading.Lock())

        # Double-checked locking: only one thread creates the instance
        with lock:
            if cls not in cls._instances:
                print(f"Creating instance of {cls.__name__}")
                instance = super().__call__(*args, **kwargs)  # calls __init__ once
                cls._instances[cls] = instance

        return cls._instances[cls]
```
```python
from threading import Thread
from singleton_safe import Singleton

class ThreadSafe(metaclass=ThreadSafeSingleton):
    def __init__(self):
        print("Initializing...")


def main() -> None:
    threads = [Thread(target=ThreadSafe) for _ in range(20)]
    [t.start() for t in threads]
    [t.join() for t in threads]


if __name__ == "__main__":
    main()
```




## Prototype Pattern

```python
from abc import ABCMeta, abstractmethod
from copy import deepcopy

class Prototype(metaclass=ABCMeta):

    @abstractmethod
    def clone(self):
        pass

class Concrete(Prototype):
    def clone(self):
        return deepcopy(self)
```

```python
import abc

class AbstractFactory(object):
    __metaclass__ = abc.ABCMeta

    @abc.abstractmethod
    def make_object(self):
        return

class ConcreteFactory(AbstractFactory):
    def make_object(self):
        # do something
        return ConcreteClass()
```

## Builder Pattern

```python
from abc import ABCMeta, abstractmethod

class Director(object, metaclass=ABCMeta):

    def __init__(self):
        self._builder = None

    @abstractmethod
    def construct(self):
        pass

    def get_constructed_object(self):
        return self._builder.constructed_object

class Builder(object, metaclass=ABCMeta):

    def __init__(self, constructed_object):
        self.constructed_object = constructed_object

class Product(object):

    def __init__(self):
        pass
    def __repr__(self):
        pass

class ConcreteBuilder(Builder):
    pass

class ConcreteDirector(Director):
    pass

class WhatIHave(object):

    def provided_function_1(self): 
        pass

    def provided_function_2(self): 
        pass

class WhatIWant(object):

    def required_function(): 
        pass

class ObjectAdapter(object):

    def __init__(self, what_i_have):
        self.what_i_have = what_i_have

    def required_function(self):
        return self.what_i_have.provided_function_1()

    def __getattr__(self, attr):
        # Everything else is handled by the wrapped object
        return getattr(self.what_i_have, attr)
```


## Dependency Injection
- https://martinfowler.com/articles/injection.html





# Structural Patterns

- https://en.wikipedia.org/wiki/Software_design_pattern

## Facade Pattern

<!-- p.129 2017-practical-python-design-patterns -->
- The facade is used not just to encapsulate a single object but also to provide a wrapper that presents a simplified  interface to a group of complex sub-systems that is easy to use without unneeded functions or complexity.
- Whenever possible, you want to limit the amount of knowledge and or complexity you expose to the world outside the system. 
    - The more you allow access to and interaction with a system, the more tightly coupled that system becomes.
- The result of allowing greater depth of access to your system is a system that can be *used like a black box, with a clear set of expected inputs and well-defined outputs*.
- Facades are often used in software libraries since the convenient methods provided by the facade, make the library easier to understand and use.
- Since interaction with the library happens via the facade, using facades also reduces the dependencies from outside the library on its inner workings. 
    - As for any other system, this allows more flexibility when developing the library
- Not all APIs are created equal, and you will have to deal with poorly designed collections of APIs. 
    - However, using the facade pattern, you can wrap these APIs in a single well-designed API that is a joy to work with.

There is not much to the facade pattern. 

You start out by feeling the frustration of a sub-system or group of sub-systems that does not work the way you want it to, or you find yourself having to look up interactions in many classes. 

By now, you know something is not right, so you decide to clean up this mess, or at least hide it behind a single, elegant interface. 

You design your wrapper class to turn the ugly sub-system into a black box that deals with the interactions and complexities for you. 

The rest of your code, and other potential client code, only deals with this facade. 

### Key Points
- Facades are often implemented as *singletons* when they do not have to keep track of state.
- Expand the point of sale system outlined in this chapter until you  have a system that you could use in the real world.
- Pick your favorite social media platform and create your own facade  that allows you to interact with their API.

Example:
```python
class Invoice:

    def __init__(self, customer): pass

class Customer:
    #Altered customer class to try to fetch a customer on init or creates a new one
    def __init__(self, customer_id): pass

class Item:
    # Altered item class to try to fetch an item on init or creates a new one
    def __init__(self, item_barcode): pass

class Facade:

    @staticmethod
    def make_invoice(customer): 
        return Invoice(customer)

    @staticmethod
    def make_customer(customer_id): 
        return Customer(customer_id)
```

## Proxy Pattern

```python
import time

class RawClass(object):

    def func(self, n):
        return f(n)

def memoize(fn):
    __cache = {}

    def memoized(*args):
        key = (fn.__name__, args)
        if key in __cache:
            return __cache[key]
        __cache[key] = fn(*args)
        return __cache[key]
    return memoized

class ClassProxy(object):

    def __init__(self, target):
        self.target = target
        func = getattr(self.target, 'func')
        setattr(self.target, 'func', memoize(func))

    def __getattr__(self, name):
        return getattr(self.target, name)
```



## Composite

- The __Composite Pattern__ is a __structural design pattern__ used to treat individual objects and compositions of objects uniformly.
- Useful for representing __hierarchical structures__ like trees, where individual objects and groups of objects need to be treated in the same way.
- This pattern simplifies working with complex *tree structures* by enabling uniform handling of individual and composite elements.

### __Key Concepts__  
1. __Component__ - An abstract class or interface that declares the common operations for both simple and composite objects.  
2. __Leaf__ - A concrete implementation of the Component that represents individual objects in the composition.  
3. __Composite__ - A concrete implementation of the Component that stores child components and implements behavior to manage them.  

### __Example__

```python
from abc import ABC, abstractmethod

# Component
class Graphic(ABC):
    @abstractmethod
    def render(self) -> None:
        pass

# Leaf
class Circle(Graphic):
    def render(self) -> None:
        print("Rendering a Circle")

class Square(Graphic):
    def render(self) -> None:
        print("Rendering a Square")

# Composite
class Drawing(Graphic):

    def __init__(self):
        self.children = []

    def add(self, graphic: Graphic) -> None:
        self.children.append(graphic)

    def remove(self, graphic: Graphic) -> None:
        self.children.remove(graphic)

    def render(self) -> None:
        print("Rendering a Drawing with:")
        for child in self.children:
            child.render()

if __name__ == "__main__":
    # Create leaf objects
    circle = Circle()
    square = Square()

    # Create a composite object
    drawing = Drawing()
    drawing.add(circle)
    drawing.add(square)

    # Render all elements
    drawing.render()

    # Create another composite
    group = Drawing()
    group.add(Circle())
    group.add(Square())

    # Nest composite inside another composite
    drawing.add(group)

    # Render again
    print("\nRendering updated Drawing:")
    drawing.render()
```

### __Output:__
```
Rendering a Drawing with:
Rendering a Circle
Rendering a Square

Rendering updated Drawing:
Rendering a Drawing with:
Rendering a Circle
Rendering a Square
Rendering a Drawing with:
Rendering a Circle
Rendering a Square
```

### __How It Works:__
1. __Leaf nodes (`Circle` and `Square`)__ implement the `render()` method directly.  
2. __Composite nodes (`Drawing`)__ store a collection of child components and delegate rendering to them.  
3. The client code can treat both individual objects and groups uniformly because they adhere to the same interface (`Graphic`).

### __Use Cases:__
__GUI Systems__
    - Windows, panels, and buttons.  
__File Systems__
    - Directories containing files and subdirectories.  
__Graphics Editors__
    - Shapes grouped into layers.  
__Organization Structures__
    - Employees and departments.  

Examples

```python
class Leaf(object):

    def __init__(self, *args, **kwargs):
        pass

    def component_function(self):
        print("Leaf")

class Composite(object):

    def __init__(self, *args, **kwargs):
        self.children = []

    def component_function(self):
        for child in self.children:
            child.component_function()

    def add(self, child):
        self.children.append(child)

    def remove(self, child):
        self.children.remove(child)
```


# @property

- `@property` exposes method-backed attributes with normal attribute access syntax.
- Use it when an attribute needs validation, computed values, lazy loading, or a stable public API while the internal storage changes.

```python
class SendEmailGetSet:

    def __init__(self):
        self.init_email = ''

    @property
    def email_addr(self):
        return self.init_email

    @email_addr.setter
    def email_addr(self, new_email_addr):
        self.init_email = new_email_addr

if __name__ == "__main__":
    e = SendEmailGetSet()
    print('email: ', e.email_addr)
    e.email_addr = 'my_email@gmail.com'
    print('email: ', e.email_addr)
```

```python
class SendEmailGet:

    def __init__(self):
        self._addr = 'your_email@gmail.com'

    @property
    def email_addr(self):
        return self._addr

if __name__ == "__main__":
    e = SendEmailGet()
    email = e.email_addr
    print('email: ', email)
```

# Enums

```python
from enum import Enum

class MyEnum(Enum):
    '''
    https://stackoverflow.com/questions/52063986/custom-enum-creation-in-python
    '''
    BOB = "bob"
    RALPH = "ralph"
    ETC = "etc"

    @classmethod
    def _missing_(cls, value):
        for member in cls:
            if member.value == value.lower():
                return member

e = MyEnum('bob')
# e = MyEnum('Bob')
# e = MyEnum('BOB')
e.name
e.value
```


# Class instances

__DESCRIPTION:__
- Are created by calling a class object. 
- Has a namespace implemented as a dictionary which is the first place in which attribute references are searched. 
    - When an attribute is not found there, and the instance’s class has an `attribute by that name`, the search continues with the class attributes. 
    - If a class attribute is found that is a user-defined function object, 
        - its transformed into an instance method object whose `__self__` attribute is the instance. 
        - Static method and class method objects are also transformed. 

- See section `Implementing Descriptors` for `another way` in which `attributes` of a class `retrieved` via its instances may differ from the objects actually stored in the class’s `__dict__`. 

- If __no class attribute is found__, `and` the objects class `has` a `__getattr__()` method, __that is called to satisfy the lookup__.
- __Attribute assignments and deletions update the instance’s dictionary, never a class’s dictionary.__
    - __If the class has a `__setattr__()` or `__delattr__()` method, this is called instead of updating the instance dictionary directly.__

- Class instances can `pretend` to be `numbers`, `sequences`, or `mappings` if they have methods with certain special names. 
- See section Special method names.

- __Special attributes:__ 
    - `__dict__` is the attribute dictionary.
    - `__class__` is the instance’s class.



# Implementing Descriptors
- The following methods only apply when an instance of the class containing the method (a so-called descriptor class) appears in an owner class;
    - (the descriptor must be in either the owner’s class dictionary or in the class dictionary for one of its parents). 
- In the examples below, “the attribute” refers to the attribute whose name is the key of the property in the owner class’ `__dict__`.

## `object.__get__(self, instance, owner=None)`
- Called to get the attribute of the owner class (class attribute access) or of an instance of that class (instance attribute access). 
- The optional owner argument is the owner class, while instance is the instance that the attribute was accessed through, or None when the attribute is accessed through the owner.
- This method should return the computed attribute value or raise an `AttributeError` exception.
- PEP 252 specifies that `__get__()` is callable with one or two arguments. 
- Python’s own built-in descriptors support this specification; 
    - however, it is likely that some third-party tools have descriptors that require both arguments.
- Python’s own `__getattribute__()` implementation always passes in both arguments whether they are required or not.

## `object.__set__(self, instance, value)`
- Called to set the attribute on an instance instance of the owner class to a new value, value.
__Note:__ 
- adding `__set__()` or `__delete__()` changes the kind of descriptor to a “data descriptor”. 
    - See Invoking Descriptors for more details.

## `object.__delete__(self, instance)`
- Called to `delete` the `attribute` on an `instance` instance of the `owner class`.
- The attribute `__objclass__` is interpreted by the inspect module as specifying the `class` where this object was defined 
    - (setting this appropriately can assist in runtime introspection of `dynamic class attributes`). 
- For `callables`, it may indicate that an instance of the given type `(or a subclass)` is expected or required as the first positional argument 


# Invoking Descriptors

## `object.__slots__`
- This class variable can be assigned a:
    - `string`
    - `iterable`
    - `sequence of strings`
        - with variable names used by instances.
- `__slots__` reserves space for the declared variables 
    - and prevents the automatic creation of `__dict__` and `__weakref__` for each instance.

__Notes:__ 
- When inheriting from a class without `__slots__`, the `__dict__` and `__weakref__` attribute of the instances will `always be accessible`.
- Without a `__dict__` variable, instances cannot be assigned new variables not listed in the `__slots__` definition. 
- Attempts to assign to an unlisted variable name raises AttributeError. 
- If `dynamic assignment` of new variables is desired, then add `__dict__` to the sequence of strings in the `__slots__` declaration.
- Without a `__weakref__` variable for each instance, classes defining `__slots__` do not support `weak references` to its instances. 
- If weak reference support is needed, then add `__weakref__` to the sequence of strings in the `__slots__` declaration.
- `__slots__` are implemented at the class level by creating `descriptors` for `each variable name`. 
- As a result, class attributes cannot be used to set default values for instance variables defined by `__slots__`; 
    - otherwise, the class attribute would overwrite the descriptor assignment.
- The action of a `__slots__` declaration is not limited to the class where it is defined. 
- `__slots__` declared in `parents` are available in `child classes`. 
    - However, child subclasses will get a `__dict__` and `__weakref__` unless they also define `__slots__` 
        - __(which should `only contain names of any additional slots`).__
- If a `class defines` a `slot` also defined in a `base class`, the instance variable defined by the base class slot is inaccessible (except by retrieving its descriptor directly from the base class). 
    - This renders the meaning of the program undefined. 
        - In the future, a check may be added to prevent this.
- `Nonempty` `__slots__` does not work for classes derived from `variable-length` built-in types such as `int`, `bytes` and `tuple`.
- Any non-string iterable may be assigned to `__slots__`.
- If a dictionary is used to assign `__slots__`, the dictionary keys will be used as the slot names. 
    - The values of the dictionary can be used to provide per-attribute docstrings that will be recognised by `inspect.getdoc()` and displayed in the output of `help()`.
- `__class__` assignment works only if both classes have the same `__slots__`.
- Multiple inheritance with multiple slotted parent classes can be used, but only one parent is allowed to have attributes created by slots (the other bases must have empty slot layouts)
    - violations `raise TypeError`.
- If an iterator is used for `__slots__` then a descriptor is created for each of the iterator’s values. 
    - However, the `__slots__` attribute will be an empty iterator.


# Customizing class creation
- Whenever a class inherits from another class, `__init_subclass__()` is called on that class. 
- This way, it is possible to write classes which change the behavior of `subclasses`. 
- This is closely related to `class decorators`, but where class decorators only affect the specific class they’re applied to, `__init_subclass__` solely applies to `future subclasses` of the class `defining` the `method`.

## `classmethod object.__init_subclass__(cls)`
- This method is called whenever the containing class is subclassed. 
- `cls` is then the `new subclass`. 
- If defined as a `normal instance method`, this method is `implicitly` converted to a `class method`.
- Keyword arguments which are given to a new class are passed to the parent’s class `__init_subclass__`. 
- For compatibility with other classes using `__init_subclass__`, one should take out the needed keyword arguments and pass the others over to the base class, as in:
```python
class Philosopher:
    def __init_subclass__(cls, /, default_name, **kwargs):
        super().__init_subclass__(**kwargs)
        cls.default_name = default_name

class AustralianPhilosopher(Philosopher, default_name="Bruce"):
    pass
```
- The default implementation `object.__init_subclass__` does nothing, but raises an error if it is called with any arguments.
__Note:__
- The metaclass hint `metaclass` is consumed by the rest of the `type machinery`, and is `never passed` to `__init_subclass__` implementations. 
- The actual `metaclass` (rather than the explicit hint) can be accessed as `type(cls)`.



## `object.__set_name__(self, owner, name)`
- Automatically called at the time the owning class owner is created. 
- The object has been assigned to name in that class:
```python
class A:
    x = C()  # Automatically calls: x.__set_name__(A, 'x')
```
- If the class variable is assigned after the class is created, `__set_name__()` will not be called automatically. 
- If needed, `__set_name__()` can be called directly:
```python
class A:
   pass

c = C()
A.x = c                  # The hook is not called
c.__set_name__(A, 'x')   # Manually invoke the hook
```

# 3.3.6. Emulating callable objects
## `object.__call__(self[, args...])`

https://stackoverflow.com/questions/3369640/when-is-using-call-a-good-idea

__Summary__
- Called under the hood whenever you use something with parentheses `func(10)`.
- However, `__call__` has quite a bit of competition in the Python world:
- A regular named method, whose behavior can sometimes be a lot more easily deduced from the name. Can convert to a bound method, which can be called like a function.
- A closure, obtained by returning a function that's defined in a nested block.
- A lambda, which is a limited but quick way of making a closure.
- Generators and coroutines, whose bodies hold accumulated state much like a functor can.
- Use __call__ when youre not better served by one of the options above. 

Check the following criteria, perhaps:
- Your object has state.
- There is a clear "primary" behavior for your class that's kind of silly to name. 
    - E.g. if you find yourself writing `run()` or `doStuff()` or `go()` or the ever-popular and ever-redundant doRun(), you may have a candidate.
- Your object has state that exceeds what would be expected of a generator function.
- Your object wraps, emulates, or abstracts the concept of a function.
- Your object has other auxilliary methods that conceptually belong with your primary behavior.
- One example I like is UI command objects. Designed so that their primary task is to execute the comnand, but with extra methods to control their display as a menu item, for example, this seems to me to be the sort of thing you'd still want a callable object for.

__Description__
- Called when the instance is `“called”` as a function; 
    - if this method is defined, `x(arg1, arg2, ...)` roughly translates to `type(x).__call__(x, arg1, ...)`.

# 3.3.7. Emulating container types
- The following methods can be defined to implement `container objects`. 
- Containers usually are sequences (such as lists or tuples) or `mappings (like dictionaries)`, but can represent other containers as well. 
- The first set of methods is used either to emulate a `sequence` or to `emulate a mapping`; 
    - The difference is, for a `sequence`, the allowable keys should be integers `k` for which `0 <= k < N` where `N` is the length of the sequence, or slice objects, which define a `range of items`. 
    - It's recommended that mappings provide the methods `keys()`, `values()`, `items()`, `get()`, `clear()`, `setdefault()`, `pop()`, `popitem()`, `copy()`, and `update()` behaving similar to those for Python’s standard `dictionary objects`. 
    - `collections.abc` module provides a MutableMapping abstract base class to help create those methods from a base set of `__getitem__()`, `__setitem__()`, `__delitem__()`, and keys(). 
    - Mutable sequences should provide methods `append()`, `count()`, `index()`, `extend()`, `insert()`, `pop()`, `remove()`, `reverse()` and `sort()`, like Python standard list objects. 
    - Finally, `sequence types` should implement `addition (meaning concatenation)` and `multiplication (meaning repetition)` by defining the methods `__add__()`, `__radd__()`, `__iadd__()`, `__mul__()`, `__rmul__()` and `__imul__()` described below; 
        - They should'nt define other `numerical operators`. 
    - It's recommended that both `mappings` and `sequences` implement the `__contains__()` method to allow efficient use of the in operator; 
        - for mappings, in should search the mapping’s `keys`; 
        - for sequences, it should search through the `values`.
        - It is further recommended that both mappings and sequences implement `__iter__()` method to allow efficient iteration through the container; 
            - for `mappings`, `__iter__()` should iterate through the `object’s keys`; 
            - for `sequences`, it should iterate through the `values`.

## `object.__len__(self)`
- Called to implement the built-in function `len()`.
- Should return the length of the object, an `integer >= 0`.
- Also, an object that doesn’t define a `__bool__()` method and whose `__len__()` method returns zero is considered to be `false` in a `Boolean context`.
- CPython implementation detail: 
    - In CPython, the length is required to be at most sys.maxsize. 
    - If the length is larger than `sys.maxsize` some features `(such as len())` may `raise OverflowError`. 
    - To prevent `raising OverflowError` by truth value testing, an object must define a `__bool__()` method.

## `object.__length_hint__(self)`
- Called to implement `operator.length_hint()`. 
- Should return an estimated length for the object (which may be greater or less than the actual length). 
- The length must be an `integer >= 0`. 
- The return value may also be `NotImplemented`, which is treated the same as if the `__length_hint__` method didn’t exist at all. 

## `object.__getitem__(self, key)`

__SUMMARY:__
- Looks up mapping with square `["item"]` syntax.
- Classes can support iteration by defining (or inheriting) `__getitem__` or `__iter__`.
- In all iteration contexts, Python tries to use `__iter__` first, which returns an object that supports the iteration protocol with a `__next__` method: 
    - if no `__iter__` is found by inheritance search, Python falls back on the `__getitem__` indexing method,


__DESCRIPTION:__
- Called to implement evaluation of `self[key]`. 
- For sequence types, the accepted keys should be `integers` and `slice objects`. 
    - Note that the special interpretation of negative indexes (if the class wishes to emulate a sequence type) is up to the `__getitem__()` method. 
    - If key is of an inappropriate type, `TypeError` may be `raised`;
        - if of a value outside the set of indexes for the sequence (after any special interpretation of negative values), `IndexError` should be `raised`. 
        - For mapping types, if `key` is `missing` (not in the container), `KeyError` should be `raised`.
- Note for loops expect that an `IndexError` will be raised for `illegal indexes` to allow proper detection of the end of the sequence.
- Note When subscripting a class, the special class method `__class_getitem__()` may be called instead of `__getitem__()`.
    - See `__class_getitem__` vs `__getitem__` for more details.

## `object.__setitem__(self, key, value)`

__SUMMARY:__
- Applicable to `dict`


__DESCRIPTION:__
- Called to implement assignment to `self[key]`.
- Same note as for `__getitem__()`. 
- This should only be implemented for mappings if the objects support changes to the values for keys, or if new keys can be added, or for sequences if elements can be replaced. 
- The same exceptions should be raised for improper key values as for the `__getitem__()` method.

## `object.__delitem__(self, key)`
- Called to implement deletion of `self[key]`. 
- Same note as for `__getitem__()`. 
- This should only be implemented for mappings if the objects support removal of keys, or for sequences if elements can be removed from the sequence. 
- The same exceptions should be raised for improper key values as for the `__getitem__()` method.

## `object.__missing__(self, key)`
- Called by `dict.__getitem__()` to implement `self[key]` for dict subclasses when key is not in the dictionary.

## `object.__iter__(self)`
- This method is called when an iterator is required for a container. 
- This method should return a new iterator object that can iterate over all the objects in the container. 
- For mappings, it should iterate over the keys of the container.

## `object.__reversed__(self)`
- Called (if present) by the reversed() built-in to implement reverse iteration. 
- It should return a `new iterator object` that iterates over all the objects in the container in `reverse order`.
- If the `__reversed__()` method is not provided, the reversed() built-in will fall back to using the sequence protocol (`__len__()` and `__getitem__()`). 
- Objects that support the sequence protocol should only provide `__reversed__()` if they can provide an implementation that is more efficient than the one provided by `reversed()`.
- The __membership test operators__ __`(in and not in)`__ are normally implemented as an iteration through a container. 
    - However, container objects can supply the following special method with a more efficient implementation, which also does not require the object be iterable.

## `object.__contains__(self, item)`
- Called to implement `membership test operators`. 
    - Should `return true` if item is in `self`, `false otherwise`. 
- For `mapping objects`, this should consider the `keys` of the mapping `rather than` the `values` or the key-item pairs.
- For objects that don’t define `__contains__()`:
    - membership test first tries iteration via: 
    - `__iter__()`, 
    - then the old sequence iteration protocol via `__getitem__()`
        - __see this section in the language reference.__


# 3.3.8. Emulating numeric types
- The following methods can be defined to emulate numeric objects. Methods corresponding to operations that are not supported by the particular kind of number implemented (e.g., bitwise operations for non-integral numbers) should be left undefined.


object.__add__(self, other)
object.__sub__(self, other)
object.__mul__(self, other)
object.__matmul__(self, other)
object.__truediv__(self, other)
object.__floordiv__(self, other)
object.__mod__(self, other)
object.__divmod__(self, other)
object.__pow__(self, other[, modulo])
object.__lshift__(self, other)
object.__rshift__(self, other)
object.__and__(self, other)
object.__xor__(self, other)
## `object.__or__(self, other)`
- These methods are called to implement the binary arithmetic operations (+, -, *, @, /, //, %, divmod(), pow(), **, <<, >>, &, ^, |). For instance, to evaluate the expression x + y, where x is an instance of a class that has an __add__() method, x.__add__(y) is called. The __divmod__() method should be the equivalent to using __floordiv__() and __mod__(); 
    - it should not be related to `__truediv__()`. 
        - Note that `__pow__()` should be defined to accept an optional third argument if the ternary version of the built-in pow() function is to be supported.
- If one of those methods does not support the operation with the supplied arguments, it should return NotImplemented.



object.__radd__(self, other)
object.__rsub__(self, other)
object.__rmul__(self, other)
object.__rmatmul__(self, other)
object.__rtruediv__(self, other)
object.__rfloordiv__(self, other)
object.__rmod__(self, other)
object.__rdivmod__(self, other)
object.__rpow__(self, other[, modulo])
object.__rlshift__(self, other)
object.__rrshift__(self, other)
object.__rand__(self, other)
object.__rxor__(self, other)
## `object.__ror__(self, other)`
- These methods are called to implement the binary arithmetic operations (+, -, *, @, /, //, %, divmod(), pow(), **, <<, >>, &, ^, |) with reflected (swapped) operands. These functions are only called if the left operand does not support the corresponding operation 3 and the operands are of different types. 4 For instance, to evaluate the expression x - y, where y is an instance of a class that has an __rsub__() method, y.__rsub__(x) is called if x.__sub__(y) returns NotImplemented.
__Note__ 
- ternary `pow()` will not try calling `__rpow__()` 
    - (the coercion rules would become too complicated).





object.__iadd__(self, other)
object.__isub__(self, other)
object.__imul__(self, other)
object.__imatmul__(self, other)
object.__itruediv__(self, other)
object.__ifloordiv__(self, other)
object.__imod__(self, other)
object.__ipow__(self, other[, modulo])
object.__ilshift__(self, other)
object.__irshift__(self, other)
object.__iand__(self, other)
object.__ixor__(self, other)
## `object.__ior__(self, other)`
- These methods are called to implement the augmented arithmetic assignments 
    - (+=, -=, *=, @=, /=, //=, %=, **=, <<=, >>=, &=, ^=, |=). 
- These methods should attempt to do the operation in-place (modifying self) and return the result (which could be, but does not have to be, self). 
- If a specific method is not defined, the augmented assignment falls back to the normal methods. 
- For instance, if `x` is an `instance` of a `class` with an `__iadd__()` method, 
    - `x += y` is equivalent to `x = x.__iadd__(y)`. 
    - Otherwise, `x.__add__(y)` and `y.__radd__(x)` are considered, as with the evaluation of `x + y`. 
    - In certain situations, augmented assignment can result in unexpected errors (see Why does `a_tuple[i] += [‘item’]` raise an exception when the addition works?), but this behavior is in fact part of the data model.






object.__neg__(self)
object.__pos__(self)
object.__abs__(self)
## `object.__invert__(self)`
- Called to implement the unary arithmetic operations (-, +, abs() and ~).
object.__complex__(self)
object.__int__(self)
## `object.__float__(self)`
- Called to implement the built-in functions `complex()`, `int()` and `float()`. 
- Should return a value of the appropriate type.

## `object.__index__(self)`
- Called to implement operator.index(), and whenever Python needs to losslessly `convert` the `numeric` object to an `integer` object (such as in `slicing`, or in the built-in `bin()`, `hex()` and `oct()` functions). 
- Presence of this method indicates that the `numeric` object is an `integer type`. 
- Must return an `integer`.
- If `__int__()`, `__float__()` and `__complex__()` are not defined then corresponding built-in functions `int()`, `float()` and `complex()` fall back to `__index__()`.

object.__round__(self[, ndigits])
object.__trunc__(self)
object.__floor__(self)
## `object.__ceil__(self)`
- Called to implement the built-in function `round()` and `math` functions `trunc()`, `floor()` and `ceil()`. 
- Unless ndigits is passed to `__round__()` all these methods should return the value of the object truncated to an Integral `(typically an int)`.
- The built-in function `int()` falls back to `__trunc__()` if neither `__int__()` nor `__index__()` is defined.


