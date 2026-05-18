db = db.getSiblingDB("nasa_logs");

const batchId = parseInt(BATCH_ID);

const results = db.parsed_logs.aggregate([

    {
        $match: {

            batch_id: batchId,

            status_code: {
                $ne: null
            }
        }
    },

    {
        $group: {

            _id: {

                log_date: "$log_date",

                status_code: "$status_code"
            },

            request_count: {
                $sum: 1
            },

            total_bytes: {
                $sum: "$bytes_transferred"
            }
        }
    },

    {
        $project: {

            _id: 1,

            request_count: 1,

            total_bytes: {
                $toDouble: "$total_bytes"
            }
        }
    },

    {
        $sort: {

            "_id.log_date": 1,

            "_id.status_code": 1
        }
    }

]).toArray();

results.forEach(doc => {

    console.log(JSON.stringify(doc));

});