db = db.getSiblingDB("nasa_logs");

const batchId = parseInt(BATCH_ID);

const results = db.parsed_logs.aggregate([

    {
        $match: {

            batch_id: batchId,

            resource_path: {
                $ne: null,
                $ne: ""
            }
        }
    },

    {
        $group: {

            _id: "$resource_path",

            request_count: {
                $sum: 1
            },

            total_bytes: {
                $sum: "$bytes_transferred"
            },

            hosts: {
                $addToSet: "$host"
            }
        }
    },

    {
        $project: {

            request_count: 1,

            total_bytes: {
                $toDouble: "$total_bytes"
            },

            distinct_host_count: {
                $size: "$hosts"
            }
        }
    },

    {
        $sort: {
            request_count: -1
        }
    },

    {
        $limit: 20
    }

]).toArray();

results.forEach(doc => {

    console.log(JSON.stringify(doc));

});